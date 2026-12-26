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
| Loading screen | works | the 2014 loader's own picture; its framed picture (`loader_res.swf?140929`) is lost: REBUILT with the promotion of the week of the 2014 client, the official site's banner 天空霸王圣光飞龙震撼登场 of 28 September 2014 (Wayback Machine), in place of the CDN copy's promotions of 2026 |
| Libraries (`library/*`, `material/*`) | starts | rebuilt: 4,613 classes of the live libraries (2,182 of them stubs: mostly the live loader's; FairyGUI whole), the Flash components of 2014 (`fl.*`, from 2014 files) with drawn skins, the service container of 百田's framework, the 2014 service table (259 services, 21 of them stand-ins of later services that answer "none"); `uiskin` and `materialdata` are the live copies |
| Login, 角色 | works | rebuilt; the panel stands on the 2014 loader's picture (no picture of the 2014 login screen survives). The 角色 kept in this browser (at most three) to pick, each drawn whole in the clothes it wears (update 16: the avatar service's figure, `IAvatarService.getFullAvatar`, in place of a drawn 新手), 删除 to remove one; 创建角色 shows the 新手 in the red clothes and asks a name (随机 gives one): no 男孩/女孩 choice any more, at the player's request (as they remember the 2014 activation; the 2014 code made a boy or a girl). The page's `?autologin=<name>` logs in at once (the automated tests) |
| 存档: 导出, 导入 | works | not of 2014 (update 16): under the game, 导出存档 writes every save of this browser (the three 角色 and the account) into one file (`aoqi-revival-save-<date>.json`), 导入存档 checks such a file, asks, replaces the saves with it and loads the page again (the in-page server's writes are held while it does) |
| Game server in the page | starts | login, rooms (join, leave, user variables, chat), the server's time, the start info, the player's things and clothes (a new player's: none), the VIP standing (made a VIP in the 工具箱, else not one), the player's 精灵, battles; any other request gets its command back with nothing else |
| Boot after the login (`play.swf`) | starts | rebuilt: the 72 boot files load (10 of 2014, 62 later copies) and 4 resource libraries of 2014, the 113 services of the configuration start (table below) |
| First room (`square`, the 2014 `<defaultRoom>` for levels 1–30) | works | opens with the player in it (a new player wears the red 新手 set of 2014: hood, clothes, shoes); its picture is the 2014 one again (RECONSTRUCTED from a January 2014 screenshot: the live file's is redrawn), its code the live scene service |
| Every other scene | works for most | the page's travel bar (under the game) goes to any of the 392 scenes of 2012–2014 the 2014 configuration names: its 347 active rows and the 45 it had switched off (opened again); 352 of the 388 whose files survive open in the automated visit (43 of the 45 switched-off ones), 11 do not, 25 were not open after their wait (mostly the mini-games); 4 files are lost (table below) |
| Scenes of October 2014 to 2015 | works | the 90 scenes the game opened after the 2014 configuration and up to the end of 2015, from 万圣乐园 and 冰雪乐园 of 2014 and 元旦市集 to 五王新春园, 中秋乐园, 梵天空间, 万圣乐园 and 圣诞乐园 of 2015 (the live configuration's rows numbered 384–473; the next ones, 魂之秘境, 元旦乐园 2016 and 超神龙域, are of 2016): the boot adds their rows (`mmo.revival.Scenes2015`, `tools/gen_scenes2015.py`), the travel bar lists them (2014年10月后), their 89 scene files and a picture file of 次元圣殿 are later copies, the scene service (a later copy) has their code. All 90 open in the automated visit (89 as scenes, 晨火魔球对决 as the mini-game it is). Their own scene scripts, NPCs and activities (the live `iconfig`, NPC and activity rows of those scenes) are not added yet |
| Mini-games from the travel bar | works | a row of a mini-game (file `game/…`: 连连看, 打砖块, 晨火魔球对决 …) opens as its machine opens it (the scene manager's `loadGame`), not as a scene; 晨火魔球对决 needed the dialog class `mmo.play.dialog.DefaultPutPetPanel` of the live `play.swf`, now in the rebuilt core |
| Scene pictures | mostly 2014 | the scene files are exports of 2024 or later; 37 backdrops are confirmed as the 2012–2014 ones, 奥奇广场's is put back from 2014, the town around it looks redrawn (see "The 2014 look of the scenes") |
| World map | works | the page's 世界地图 button and the bar's 地图; the live map (the 2014 one is lost), rebuilt so that the areas and places of later years (after 2015), which the configuration does not know, are hidden with their names; each area's tip lists six of its places with their icons (the tips of 2012–2015, `mmo.revival.MapTips2015`); every kept area opens; its bar of common places is the 2013 one (RECONSTRUCTED from a January 2013 screenshot: 星辉圣殿, VIP殿堂, 奥奇广场, 商业街, 奥奇学院, 妙妙集市, 星神馆, 中心大道, 家族大联盟), with the "you are here" head; each bubble takes the clicks over its own picture and name (update 17: the second row's and VIP殿堂's had been placed above and beside their pictures); its search lists no 精灵 (the 精灵 dictionary needs a later data library) |
| Walking, exits | works | click to walk; walking into an exit goes to the next scene (奥奇广场's boat → 商业街, its right end → 奥奇学院 …); an exit of a later scene file to a place of later years is left shut; on the restored 奥奇广场 the player walks on the 2014 plaza |
| Scene scripts (交互) | works for most | each scene's scripts of the 2014 configuration (`iconfig`, 395 in 222 scenes) load and start when the scene opens (the scene script service is rebuilt; a script that is an activity is handed to it through a stand-in, `mmo.revival.ActivityInteract`); the 670 files of 2014 that the scripts and activities name (their panels, movies, things in the scenes) were fetched. An automated visit of 367 scenes by the travel bar (the 6 dungeons and the 14 mini-games open their own way) found 7 scripts that stopped on an error; all 7 start now (update 06: the counters of `TempActivityExtension` 1005 for 冰淇布 and 梦之队, the 2014 arguments of `FormationDefine` for 奥义星格, the crypto helpers behind `ConfuseInteger` for 小空的英雄战气, a login script that needs a scene started with the first one, a script's error logged with where it stopped). The requests no rule of the server answers get the empty answer of the shape their code reads (RECONSTRUCTED), so most panels open on their first state; the tips of the scripts use the 2014 tip frame (`library_res/common_res_tips`) |
| 采集 (gathering) | works | the gathering points of the scenes (the live `gather/gather`, its points of 2012–2014: 海星草 in 蓝龙湾, 蓝龙圣殿 and 望龙台, and the others): a click asks "这是…，现在就采集吗？", the player walks there and gathers for five seconds, and the server gives the point's item (update 17, `gather.ts`; RECONSTRUCTED: one a gathering, five gatherings at a point a day; before, the gathering never ended); the items are in the 个人信息 card's 物品栏 (收集品) |
| Music | works | each scene plays its 2014 piece (`mu` of the configuration, `music/ms_*`, 22 of the 23 pieces survive); the few rows without one, misspelt or with the lost `ms_zuma` play the town's `ms_home`; the page's 音乐 button switches it off and on |
| Control bar, chat line, place plate, side icons | works | REBUILT from a January 2014 game screenshot (the 2014 modules are lost, the live ones are FairyGUI): the chat line talks to the room (the 2014 talk bubble), the place plate names the scene; every button opens its panel; 动作 plays the one action the 2012–2014 clothes carry (see "The 2014 interface"). Update 17: the 奇奇 in the VIP badge's pot is the 2014 one, on its own 2014 pictures and films (`robot/roboticonresource`: the plain 奇奇; `_vip`: the winged VIP 奇奇), REBUILT service (`robot/roboticonservice2014`; update 16 had a still picture cut from 2012 photos): it plays one of its films when the player comes, now and then, and under the pointer ("点我了解更多VIP特权！"); a click, like the badge's, opens VIP特权 |
| Activity HUD (`CommonHud`) and the HUD icons | works | REBUILT on the surviving 2014 HUD activities (`commonhud/hudres/<key>/`: the icon, its panel and the panel's extra pages; 30 more of 2014 fetched from the CDN). The bars are kept as the player asked (update 12): the activities' icons are kept off them (空皇超进化, 大地主宰, 魔尊降临, 月夜狂欢, 每日好礼, 烈焰Y, 满级龙凤, 月签到, 活跃之星, 钻石任务: `IconServiceBase.HIDDEN_KEYS`; they stay known to the code that adds them), and so is the later 奇奇 time badge that came out at the top-left corner. The top-right row reads 精灵图鉴, 王者之路, 任务 with 任务 at the right edge (the book at its place in the January 2014 screenshot: the row's first icon; videos of the game of 2012–2014 show 任务 at the right, 王者之路 left of it, and 精灵图鉴 at the top left in 2012 and January 2013). 王者之路's picture is cut from a video of 28 September 2014 (`aoqi.100bt.com/shipin/194757.html`); 精灵图鉴's is drawn (in every video found it is under the uploader's watermark). 王者之路 opens its map, 精灵图鉴 the 图鉴 (next row) |
| 精灵图鉴 | works | REBUILT (`petcollection/petcollection2014`: the 2012–2014 module is lost, the later ones are FairyGUI panels the 2014 client cannot show; no picture of the 2012–2014 panel was found): in the colours of the 2014 精灵背包, the 精灵 of 2012–2015 in the dictionary (1,681 of the 2,261 have a page there, in its order), 24 a page, those not had yet in grey; 全部 / 已拥有 / 未拥有, a 系 filter and a name search; the chosen one's figure, number, 系, 职业, height and weight, words and 获得方式; 已收集 N / 1,681. The server answers which 精灵 the player has had (`2_35_0` rids: those in the bag and the warehouse, and every one given or caught since update 12) |
| Battles | works | the live battle module, rebuilt from its decompiled copy for the 2014 client (its 2014 copy is lost): the 2014 loading screen, battle backgrounds, battle figures and skill effects; the battle fought by the server by simple rules of this project (RECONSTRUCTED: the 2014 server and its rules are lost); the result panel, then back to the scene. Wild 精灵 stand in the scenes of the 2014 configuration (`wpconfig`, 81 scenes); clicking one fights it. The player's side is the 精灵 placed on the current formation (战术), at their cells (update 17; before: the bag's first three), the first three of the bag when none is placed. A win gives the fighting 精灵 experience (levels, and evolution along the pet dictionary's line: 小爆 → 爆爆 at 20 → 爆爆龙 at 50) and may catch the wild one (the battle's catch panel; it joins the bag, or the warehouse past six) (RECONSTRUCTED rules). Quest opponents fight too. Update 16: the 21st battle of a session (and every 31st after it) asks the 2014 anti-cheat question ("click the 精灵 shown"), whose picture (`anticheat/anticheatservice_res`, January 2014) was missing: every battle after the 20th waited for ever. Not yet: items |
| Game calendar | works | a new world starts on 1 October 2014 (10:00, China time), the day after the 2014 configuration's, and runs on with the real clock (kept in the browser): the activities, the newbie quest's version, the rare wild 精灵 go by the 2014 dates; `?date=` sets another day |
| 任务 (quests) | works | the 2014 quest panel 奥奇任务 (`taskpanel/taskpanel_res` of January 2014: its art and its whole code, the list and the page setter; only its service is lost: REBUILT, `taskpanel/taskpanel2014`, which loads it and puts it up): one list with two groups, 本周热点 (the quests that can be begun and those under way) and 冒险推荐 (the same and those finished this week), each row with its icon (`taskpanelicon/`) and its mark (new!, 进行中, 完成); a click shows the quest's page of 2014 (`taskpanelbg/`, `taskpanelres/tp*`: the story, the reward, 现在就去, and for a quest under way its steps, page by page); the panel opens on the 2014 picture 最精彩的故事! (`taskpanel/taskpaneldefaultbg`). Which quests are listed is the 2014 code's choice (a quest with a chapter, not daily, on; the chapters of the quests of 2012–2014 RECONSTRUCTED from the live list, `tools/gen_taskdefines2014.py`). The 576 quests of 2012–2014 (the live quest list cut to them, with the newbie quests 0 and 1 of 2012: `task/taskdefines` REBUILT), their 254 scripts (`taskext/`: 130 of 2014 from the CDN, 22 later copies, 2 REBUILT). The server keeps each player's quests: opening (the ones that open by themselves too), steps, finishing with a reward (RECONSTRUCTED: 金币; the newbie quests' 精灵), the steps the server checks (beating, catching 精灵, a quest's opponents). The newbie quests are those of 2012, REBUILT after the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html: its flow, its pictures and the first lines of its talks; the scripts of 2012–2014 are lost, the CDN keeps only the rewrite of 2016), with the quest's own tip panels that survive (`tasktips/tasktips0` of 2014, `tasktips1` a copy of May 2015 of the tips of before 2016): a new player starts with no 精灵 in the 精灵中心's copy; 乐飞 welcomes them and they choose 小酷, 小爆 or 小蓝 ("选择属于你的精灵吧!", the 2012 picture: the three standing on magic circles of their colours over the room's light-blue pad with its glowing ring, the room not darkened, the title in yellow-to-orange letters with 精灵 in blue; the one clicked gets the card of the picture on the pad: an orange band with a flame and its name, its figure on a faint magic circle, the dictionary's words, 就选它啦); 乐飞 sends them to buy 精灵球 (林林奇's tip, GO to the 道具店's copy); 林林奇's counter (初级精灵球 200 金币, 高级 500, "购买一个 精灵球"); 乐飞's tip; the catching lesson: a fight with a 小土猪 in the 精灵中心, caught for the ball; 格兰特's tip; his 战术 lesson (the 战术 button, the 小土猪 and a free cell of the grid, the close button) and a practice fight; 乐乐's tip; the 魔术之泉 of the 精灵医院's copy ("点击进行 补血"); 乐乐 gives 小迈 ("我们一起去冒险吧!"), and the player goes on in the 精灵医院. The pointers are drawn in the look of the 2012 pictures (`mmo.revival.newbie2012`). The other lines of the talks are written for this game. A player who had begun the 2016 copies has them ended where they were |
| NPCs | starts | the scene NPCs stand in their scenes with their pictures and quest marks; clicking one shows its talk (the NPC panel's pictures: a later copy); menus to test |
| 家园: 小屋 | works | the server's house (the house, the furniture placed in each room, saving changes, another house); a new player has the 奥奇小屋 with its fixed things, wallpaper and floor; the house bar lists the four NPC houses (林林奇, 诗诗, 乐乐, 咚咚), which open. Update 14: 一键装扮 (its kit pictures `furniturekit/kit1–7` fetched), 邮箱 with 我要提问 (its question bank, a later copy), 访客, 精灵; the 仓库 (精灵 warehouse) REBUILT in the 2014 bag's look (`petwarehousev2/petwarehouse2014`: the later one needs FairyGUI panels and pictures of 2026): the 精灵 kept there, 放入背包; the farm's door (an activity of later years, 活动已结束) goes to the 2014 farm again (`mmo.revival.Revival2014Farm`); update 17: the furniture reaches the furniture service in the shape it reads (`{id, tn, un}`: its start had thrown "没有家具： 0" at every boot), and the interface's right column (精灵手册, 精灵, 仓库 → 精灵仓库, 访客), laid out by the later art for a wider stage, is moved in from the stage's edge |
| 明星好友 (the four NPC houses) | works | 林林奇, 乐乐, 诗诗 and 咚咚 in their houses with the live friends' module and its config (`npcbuddy/`, the friends' panels `npcbuddy/npcbuddyres/npcbuddy2/3/52/174` and games `npcbuddygame2/3/52`, fetched in update 14): 明星打工 (once a day each: 200 金币, a 大经验果, sometimes 200 or 500 more, favour +1), 专属祝福 (林林奇's fruit by favour level as his panel's table: from 10级 3 小经验果 to 50级 2 天星果; the others' battle blessing), 明星礼品店 (the config's gifts at its prices, the day's stock, favour by whether the friend likes it), 明星挑战 (from favour level 5 and 15, the battle fought by the server, the fight score and its exchange: 初级精灵球, 200 金币 and the friend's egg, 小梦气球 or 海贼王挂钟), each friend's game (林林奇's, 乐乐's 爱心答题, 诗诗's stars) and its reward by score, the favour-level prizes, 写信 (sent as feedback, as in 2014), talk. RECONSTRUCTED: the daily counts, the extra pay's chance, the games' and the level prizes' rewards, the friends' line-ups. The 工具箱's `friendFavour(id, favour)` sets a friend's favour for testing (read at the next login) |
| 家园: 农场 | works | the server's farm (lands, planting, growing by the game's clock, picking into the bag, weeding, opening land for 金币; RECONSTRUCTED rules, the seeds of the client's table) with its 2014 seed and crop pictures; the first visit's lesson and its present of seeds; the bar's friends' ranking (the player alone). Checked in update 06: the 16 fields drawn (6 open, the others to open), a seed planted from the 口袋 and its sprout there after going away and back, the farm's experience; the farm interface and fields are later copies (the 2014 ones are lost), so their parts of later years show (农作物种植时间减半, 成熟提速, VIP 一键收获); their two notices of later years are hidden |
| 黄金海岸: 游泳 | works | the pool of the 2014 scene script (`interactext/swimmingpool`, a copy of 2019, with the scene's 更衣室, 告示牌, beach and water): 30 minutes a day (20 more for a VIP), the swimsuits, the double-experience drink (5 钻石), into the water with the 精灵 that follows (the player drawn swimming for the room, the user variable `6`), its experience as the bath house panel reckons it, every 30 seconds with the countdown, out of the water when the time is up; the later scene's own click on the bath house (the later activity swimmingpool, which said 该活动已下线) is left to the 2014 script. RECONSTRUCTED: the day's time |
| 宝石山: 宝石探险 | works | the only copy of 宝石山 is its picture of December 2014, where 宝石探险 (the jewel game) took the place of the mine of 2012–2014: the game of December 2014 (`jewel/game/jewelgame`, its guide and its eight panels fetched), through the live module's controller (REBUILT service `jewel/service/jewelservice2014`: the live service only says that 宝石探险 was taken down): five rounds a day, the rounds of the game, the gems dug (红 黄 蓝 烈焰 天空 王者 神之 时空宝石) given to the player, the level by rounds played, the 30 achievements and their 宝石积分, the exchange of 宝石积分 for its six clothes (once each), more rounds for 金币 or 钻石, the ranking (the player alone). 宝石山挖矿 (`interactext/digstone`), which works the mine of the earlier picture, is left out (the scene has no mine). 宝藏之旅 stands on the scene (its files fetched). RECONSTRUCTED: the rounds a day, 20 金币 a layer |
| 宝石山港口 | works | the scene, its NPCs and exits; its 伟大航路 ship shows the later notice that 伟大航道 is offline: the 2014 module (`onepiece/onepiece`) survives only as an empty copy of 2025 (lost) |
| 传奇真龙 (商业街) | works | the five trials of the dragon (金 木 水 火 土; 12 fights a day, 一键通关 and 一键获得 for their 钻石 prices, the 水 trial's damage range drawn again for 12 钻石), then the 精灵 传奇真龙: the 2014 script survives only as a copy of 2016, which opens its panel at once; the scene shows the dragon of its 2014 picture (`interactext/legenddragon/et_res`) and opens it on a click; its panels (`legenddragon_res`, `fightpanel`, `tips_res`) fetched. RECONSTRUCTED: the dragon's levels, the fights (the server's simple battle; the trials' special rules are not played), the 水 ranges' upper ends |
| Activities | works for most | the activity service rebuilt for the 2014 configuration's 72 activities (the later lists it looked for are absent: none): their things stand in the scenes (`newactivitysceneobjectconfig`) and open their panels (update 16: 兑钻送海神波塞冬 / 火神普罗米修斯 on 奥奇广场 and VIP殿堂, 1钻经验步步高, and the scene scripts 修炼兑换 and 战斗力狂飙仪 on 奥奇广场 are left out at the player's request: `ConfigCompat.LEFT_OUT_OBJECTS`, `LEFT_OUT_SCRIPTS`); the activities of every scene (活跃之星, 强化之星, 圣灵系列精灵, 满级龙凤签到送 …) put their icons in the HUD; the login's activity scripts no longer open their panels at once (their later copies are purchase promotions). The server: 满级龙凤签到送's seven days of sign-in (RECONSTRUCTED rewards: 1,000 金币 a day, the 精灵 picked on the third and seventh); 1钻经验步步高 (three chances a day: 10,000 experience for 1 钻石, five rounds of ×1–×3 at the code's prices, given to a 精灵); the requests of the others get the empty answer of the shape their code reads (`data/answers2014.json`, worked out from the decompiled code of 625 requests: 232 shapes), so their panels open on their first state (rewards not yet given). Update 06: 圣灵系列精灵's 卡之灵 (the boss's card, the fight or 28 钻石 for the 精灵 卡之灵, then one of the three gifts: 2000 金币, 16 超级经验果, 3 小学习力药水; RECONSTRUCTED odds and boss); the counters and marks of `TempActivityExtension` (1005) that scene scripts read; answers worked out by hand where the inferred ones made a script stop (`data/answers2014-manual.json`: 圣灵系列精灵's other spirits, 满级五王, 在线守护, 小空, the later 五天礼包 hidden). Update 14: 32 files the 2014 activity configuration names that were not yet fetched are fetched (later copies: 宝藏之旅 on 宝石山, 百吉福's 神奇密码兑换 on 商业街, 挑战魔尊, 战斗力狂飙仪's 金球大战, 学习实验室, 超级天空霸王 …); a scene script whose file came after the player had left its scene no longer stops the next scene's scripts (they were left unstarted: no HUD icons, no scene things); the 年费倒数·次元圣使 icon (the year VIP of 2015, which a later login script put at the top left for a VIP) is kept off the bar |
| 王者之路 | works | REBUILT on its 2014 pictures (`kingroad/kingroadservice_res.swf`, 2014-08: the map of 王者之路, 七宝神殿 and 飞龙圣殿 with the guards in their states, the 挑战 panel with the guard's page of the pet dictionary, the box, 每日升级): the seven guards of 王者之路 one after another, each with four 精灵 of its scene (the first win gives the guard's 精灵 and 金币), the elite mode after the seven; 七宝神殿's six (8–13) fought in their 道 in any order (update 19, `daos.ts`), 飞龙圣殿's six (14–19) in their seals, the day's 升级 (RECONSTRUCTED rules; the 2014 module is lost and the later one is closed). Opened as in 2014 from 乐天's 冒险大全 (乐天庄园) → 精灵冒险 → 王者之路 (`interactext/adventure`, its 2014 panel fetched), from 奥奇指引 and the scene scripts that name it; the 道 scenes wait for its data (功夫道's own fight, `2_9_*`, is the eighth guard's); update 17: the seven guards of 王者之路 stand in their scenes (森林, 末日山, 蓝龙湾, 沙之城, 卡雅, 冰雪方舟, 落星草原: the 2014 configuration's scene script `interactext/kingroadguarder`, REBUILT, its CDN copy is an empty one of 2019), their big picture on a pedestal with "守护者 <name>"; a click opens their 挑战 panel; the panel's bubble names the guard (the art's placeholder 名字名字名字 was shown) and its GO opens the day's 升级; the fights are those of the current formation's 精灵; update 19: the order and numbers of 2014 (the 2015 module of the same pictures), the 七宝神殿 and 飞龙圣殿 pages' hover panels with GO |
| Mini-games | works | the game service of the later game files (`game/gameservice`, whose code the later copies of the games use) starts with the game; the 游戏王 files of 2014 (`gameking/`: the start panel, each game's start picture and icon; 21 fetched) — a game's machine in its scene (精灵连连看 in 精灵中心 …) shows the 2014 start panel, the game loads and plays, and its end is paid by the server (金币 by the score: 精灵连连看 by its own panel's rule, score ÷ 9; the best scores kept) |
| 工具箱, 沙盒 (under the game) | works | not of 2014, for testing (as in aola-revival): the 工具箱 gives any of the 2,261 精灵 of 2012–2015 (section below) at a level into the player's bag (the game's own bag shows them from the next login; its 出战 puts one on the current formation, first), 钻石, 金币 and 经验果, a piece of clothing by its number, and makes the player a VIP (成为 VIP: the level chosen, VIP 1 if none; or a level, or none, by 确定; for a year; see VIP below); the 沙盒 fights 精灵 of one's choice, or the wild 精灵 of the scene, with no reward |
| 战术: 阵型 | works | update 16: the formations have their 2014 levels again (the later classes keep every formation at level 10: 格挡阵【10】级 格挡率+20%): learned at level 1, 阵型升级 to 10 for 金币 (1000 × the level), the bonus growing with the level (格挡率+2% at level 1 … +20% at 10) (RECONSTRUCTED: costs and steps; tools/data/core-patches.json, `mmo.revival.FormationLevels2014`, the server's `2_2_13`); 智慧阵 and 奇迹阵 are had like the others (update 18: every player has all eleven from level 1); 阵型学习 in 战术空间, 大地空间 and 天空空间: the 九宫精灵 (弹弹, 问问, 当当, 绝绝, 双双, 魔魔, 闪闪, 准准) open the 2014 学习/挑战 panel again (REBUILT scene script `interactext/formationstudy`: the CDN keeps the rewrite of 2016, which only gave their eggs), with its story cartoons and pictures of 2014 (`formation/cartoon1–8_res`, `studysuc2–8_res`) and the 阵型升级 panel (`formation/upgradepanel_res`, a copy of 2022), and its quest teaches the formation when it ends. The formations stay 高阶 (the later class makes them so; their 升阶 is refused) |
| Shops: 道具店, 服装店, 家具店 | works | update 16: the catalogs of the 2014 configuration have their pages (722 files: 小美优品, 钻石服装册, VIP服装册, 家具手册 …, mostly copies of January 2014) and buy through the 2014 buy panel; a VIP pays the goods table's VIP price as the panel shows ("VIP或者特价为你节省了"); the 道具店's counter, 精灵 egg machine and 材料手册, which the later scene class no longer wires, open the 商城's 道具 and 精灵 pages and the 材料手册 again, its 精灵球 machine has its panel (`shoppingpanelres/buyball`, a copy of 2025); the 家具店's two catalogs (优品家具, 精品家具) are put back on its wall from its scene file (`mmo.revival.SceneDoors2014`) |

## What is still missing (survey of update 15)

What a player of 2012–2014 would find missing or not as it was, by why.

| Kind | What | Why |
| --- | --- | --- |
| Lost | the 动作 panel, and actions other than the clothes' own | the 2014 panel is lost; the clothes of 2012–2014 hold standing, walking, riding and flying frames and one more row (5 frames: the figure blinks and moves its arms), which 动作 now plays (update 16); no sitting or dancing |
| Lost | 伟大航道 (宝石山港口's ship) | `onepiece/onepiece` survives only as an empty copy of 2025; the ship shows the later notice that it is offline |
| Lost | 宝石山挖矿 | the mine was in 宝石山's picture of 2012–2014; the only copy of the scene is its picture of December 2014 (宝石探险 in its place, which works) |
| Lost | 雷霆塔, 家族领地, 精灵道, 萌地盘 and the other scenes in the scene table marked lost | no file survives |
| Later look | the town around 奥奇广场 (中心大道, 商业街, 奥奇学院, 精灵医院, 奥奇银行, the shops, 图书馆) | the scene files are later redraws; the official site's articles of 2012–2014 show 商业街 and 中心大道 only darkened behind talk boxes or decorated for a season (see "The 2014 look of the scenes") |
| Later look | panels that survive only as later copies (战术, 精灵仓库 before update 14, the farm's interface …) | their 2014 copies are lost; REBUILT in the 2014 look where 2014 pictures survive (精灵背包, 商城, 个人信息, 精灵图鉴, 王者之路, VIP特权, 仓库) |
| Partly | activities whose requests the server answers with an empty answer of the right shape (`data/answers2014.json`) | their panels open on their first state, but their rewards are not given: the server rules of each are written one by one (done: 卡之灵, 满级龙凤, 1钻经验, 传奇真龙, the 明星 friends, 游泳, 宝石探险 …); seen in the visits of update 15 without rules: `ActivityExtension` 37_139, 37_164, 37_210, 37_269, 37_275, 37_316, 37_417; `NewTempActivityExtension` 90_23, 90_61, 90_65, 90_68, 90_142, 90_146, 90_193; `VipActivityExtension` 88_19; titles (11_4), pet gifts (107_00), the arena (16_*), 奇奇 (27_*), achievements (117_*), mail (62_*), mounts (129_*) |
| Single player | friends, visits, the rankings, team play, the arena against others | the revival runs one player in the browser: the friend list and rankings hold the player alone |
| Errors left | `PlayerEffectExt.getDressSuitIdByAvatarInfo` (#1009 when the clothes change), the daily task's arrow in 林林奇's house (`dailytask/dailytaskservice`, a copy of 2026 without it), `ResScheduler` (#1009 once at boot) | later code asking for what the 2014 game does not have; harmless |

## Findings of update 16

- **Battles with wild 精灵** work (clicking one walks to it and fights); what stopped them was the
  2014 anti-cheat question at the 21st battle of a session, whose picture was missing (fetched now).
  A click that lands as the 精灵 walks out from under the pointer only walks (as in Flash: the click
  needs the press and the release on the same 精灵).
- **The 农场 from the 家园** opens (the house's farm door, 小屋 → 农场, in the visits of updates 14–16).
- **The 副本 doors**: the six 精灵副本 of 2014 (童年幻境, 蓝龙神庙, 草原迷宫, 炽焰溶洞, 闪电遗迹, 镜花水月)
  open from their places in their scenes (a round place over the door the later scene still draws, its
  tip names the 副本) and from the 副本 panel's GO (which points at the door with the 2014 arrow).
- **The 2014 quest panel was another one**: its art survives (`taskpanel/taskpanel_res`, January 2014):
  奥奇任务, one list with the groups 本周热点 and 冒险推荐 (items marked new!, 进行中, 完成) and the quest's
  page beside it. Update 17 found that file holds the panel's code as well (the list, the model, the
  page setter): only the service that opened it is lost. It is REBUILT (`taskpanel/taskpanel2014`) and
  the game shows the 2014 panel; the later 奥奇故事 (`taskpanel/taskpanel`) is no longer loaded.
- **Files update 15's archive missed**: names the client builds (catalog pages, a panel's `_res`, a
  numbered series: `formation/cartoon1`…, `aoqiguide/panelpageres/page1`…) and names in the code of
  later copies of 2014 files. Update 16 scanned the game's files for the names they load: 2,261 found on
  the CDN (1,825 of them copies of 2012–2015), see ARCHIVE.md.

## Findings of update 19

- **七宝神殿**: the page's six guards were not those of their pictures (千鸟丸's place gave 功夫熊猫's
  fight) and fought alone. The 2015 kingroad module of the same 2014 pictures (`kingroad/
  kingroadservice.swf` of 2015-05) gives their order and numbers (8 千鸟丸, 9 功夫熊猫, 10 芙拉洛, 11
  雷克萨, 12 光明狮王, 13 幽冥灵主; 14–19 the seals of 飞龙圣殿), which the 2014 scripts of the 道 and the
  seals use too. On the map they now show their panel (`GuardPanel_res`) when the mouse is on them,
  with GO to their 道 (or to 飞龙圣殿); the crystals light as they fall. They are fought in their 道,
  as in 2012–2014: the six 道 scripts of 2014 survive and asked the server for commands it had no
  rules for (`2_8`, `2_10`, `2_11`, `2_15`, `2_16`; `2_9` gave the panda alone). The server now plays
  them (`daos.ts`): 忍者道 (find the real 千鸟丸 among five 影分身; the real one fights with four
  影千鸟丸, the others are 忍者木桩, as in the 2012 video "威震天下VS忍者道"; 10 钻石 show the real
  one), 功夫道 (七步梅花桩: five 梅花怪 at each step, 不良状态 that weaken the panda's fight, then
  功夫熊猫), 精灵道 (芙拉洛 calls five of the ten 召唤精灵, each making her stronger; three fights to
  weaken her), 超级道 (雷克萨 with 4–8 雷兽: five wins, a 雷兽 more each win and less each loss),
  天空道 (光明狮王 flying with four 小飞兽, five rounds, the binding magic) and 幽冥道 (幽冥灵主
  training in the dark for ten rounds, the 幽冥兽's 增益, the 圣灵石). Each boss gives its 之魂; one
  之魂 calls the 道's 精灵 (飞鸟, 熊猫小宝, 芙拉, 雷克, 小飞狮, 小幽冥), and catching it (a 精灵球
  armed) marks the guard. 七宝神殿's own script (a later copy) never put its map in the scene: its six
  doors and the door to 飞龙圣殿 are put back (`SceneDoors2014`). RECONSTRUCTED: levels, the strengths
  (see `daos.ts`), 5 之魂 a day.
- **王者之路**: the seven guards fight with four 精灵 of their scene beside their boss form (60061
  撒古特 …: the 2012 video "怎样打败撒古特" shows 撒古特 with four forest 精灵); the powers shown are
  2014's (2500–5500, elite 6000–18000; they were later years'). The fights of 圣光宝剑 and 圣翼飞龙 on
  the map were later years' and are gone (the pages' main lights hold the crystals, as in 2015).
- **捕捉**: the 2014 rule (the later handbook's 精灵捕捉 page): a 精灵球 is armed in 战术 ("战斗前，点击
  装备": the 装备 badge over 战术, and 战术's 战斗道具 tab: the armed ball, the balls owned, how many to
  arm); a beaten wild 精灵 is caught by the armed ball, one used each time (高级 twice as sure, 100%
  sure). A pet clicked runs: the player follows it until the fight starts.
- **家园**: the 小屋 has the 2014 room's 精灵仓库 machine and 精灵图鉴 book; the 仓库 panel is REBUILT
  on the 2014 picture (the capsule machine: the chosen 精灵's card and page, 精灵仓库 · 精英仓库 · 放生
  仓库, sorting, 设为精英, 放生 and 取回). The 精灵手册 has its frame and close button (the 2015 pages lack
  their own).
- **World map**: VIP殿堂's bubble is the crystal spire of a player's screenshot of 2015 (the 2013
  picture has the player's head over it).
- **Videos**: every video of the official site (66, May 2012 – April 2013; the site's lists end
  there) was fetched and looked through for this round: the 道 fights, 王者之路.

## Findings of update 18

- **空间 activities** (失落之地's 光之空间, 暗夜空间, 过去空间, 未来空间, 合体空间): their 2014 scripts
  asked the server for commands it had no rules for (`37_75`–`37_82`), so their panels showed
  "undefined". The server now plays them (`spaces.ts`): 圣光羽 (calling 光羽 with 光明之星/晶/魂, its
  fight, 5 levels twice a day, 天赋, the collecting game), 暗影翼 (five trials of the cannon game for
  the 暗影翼精灵蛋, the follower's training), 疾雷刃 (the 记忆空间 game's 过去碎片, the seal: 2 大经验果,
  200 金币 or 雷刃, 1 碎片 a level), 冰封盾 (时之印记, the catching clock and 冰甲's fight, the level
  clock, 天赋) and 空间创造者 (the four 精灵 of 50 or more put in and gone in 创世合体, the 攻击, 防御
  and 全能 challenges a day apart, 创世剑/盾, 空间之石 weakening it, 胖噜噜 leaving 空间之石).
  Twelve panel and film files were missing (7 of 2014 fetched, 5 later copies). RECONSTRUCTED: the
  odds, the games' item counts, the challenges' strengths (see `spaces.ts`).
- **Battles**: beside each side's card stood a star with hp, shield and power bars: the later
  battle's "representer" (a fighter standing for the player, of later years); it is kept unseen.
  Clicking a wild 精灵 that walked on still often failed: the click that ended the press cancelled
  the chase (the walk stopped where the 精灵 had been); it is kept from the scene now.
- **精灵背包**: every 精灵 showed less than full hp (the server's own battle numbers were sent as its
  hp); a 精灵 at full health now shows the client's own maximum, and 全体恢复 tells the client so.
- **战术**: every player has all eleven 阵型 of 2014 from level 1 (the ways of learning them do not all
  work here); levels raised are kept. The battle-item slot (精灵球) has server support (`3_1_1`–`3_1_4`)
  but no place in the later 战术 panel yet: the later battle-item panel holds battle looks only.
- **精灵 eggs** in 礼包 now hatch like eggs bought (圣光羽, 暗影翼, 疾雷刃, 冰封盾 礼包 …).

## Findings of update 17

- **Wild 精灵**: a sweep of the 81 scenes of `wpconfig` (`aoqiRevivalWildCheck`) found every wild
  精灵 standing where the player can walk, with its figure, but in 巨石阵 (白铃: its figure was missing,
  fetched now) and 秘密森林 (hidden by its scene script). Scenes with wild 精灵 in the configuration
  but no places for them (爱心岛, 光之空间, 未来空间, 合体空间 …) show none in 2014 too. Fights failed
  mostly on the click: a wild 精灵 wanders, and the press and the release seldom both landed on it;
  the walk to it now begins on the press. A hosted copy can also refuse files when a scene asks for
  many at once: the service worker tries again (a wild 精灵 with only its shadow).
- **龙城六灵**: the stones of 龙城 (巨灵神殿, 龙城之门, 醉花迷谷, 火云山, 桃源崖壁) did nothing (the
  later scene classes that opened the panel are not used); they open the 龙城六灵 panel (the global
  script `sixlinghud`, the 2014 picture), whose buttons go to the six places and 精灵团队力量. No
  animation that fails to load was found behind them.
- **The 2014 quest panel's groups**: the 2014 code fills 本周热点 and 冒险推荐 from the same lists; a
  picture of November 2012 shows the week's new quests in the first and the others in the second,
  which the rebuilt service does (RECONSTRUCTED).
- **The boot**: the services asked for after the boot were started twice (by the container's
  initOnGet and again by the boot); the boot no longer starts one the container has started, nor
  waits for SceneService without a time limit. Eight <concurrentservice> services that miss the wait
  in nearly every boot are started without being waited for. A module that cannot be loaded is
  called back at once with no service (the container threw, and the boot waited 30 s). The later
  interact helper's preload no longer throws in the 2014 loader at every boot.
- **The cache**: each file's version is its content (SHA-1), so a fresh checkout (the GitHub
  workflow) keeps the visitors' cached files; the page asks the browser for persistent storage, so
  that the saves are not evicted with the cache.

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
| 蓝龙湾副本 | `fbbluedragonbay` | not open after its wait (the sweep of this table was before the fix of the move-state service: an empty stand-in class of the libraries hid the module's own) |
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

The mini-games of this table (吃豆, 连连看 … 打砖块) were visited as scenes; since update 11 the travel bar opens a
mini-game's row as a game (连连看 checked), so their lines here are of the visit before.

## The 2014 interface

The 2014 control bar, place plate and side icons are lost (`controlbar/`, `commonhud/` of 2014;
the live ones are FairyGUI modules). They are rebuilt from a game screenshot of January 2014 that
survives as image 98 of `interactext/spshieldfrog/frogcollectchipgame_res.swf` (uploaded
2014-01-09): the parts are cut from it where they were (`rebuild/src/controlbar`,
`tools/gen_hud_mask.py`). `node server/test/e2e/hud2014.mjs` presses each button:

| Part | Now |
| --- | --- |
| Chat line, send button, 聊天记录 (◀ and the tab) | works: says to the room (the 2014 talk bubble over the player, `play_res.swf`), the log keeps the room's messages |
| 表情 | works: the 2014 faces (`faceview/`, January 2014) over the player |
| 动作 | one action (update 16). The 2014 action panel is lost. The clothes of 2012–2014 (`skin/a0000xx` …) hold 40 frames a part: standing and walking, the riding and flying rows, and one more row of 5 (the actions `<direction>sn`: the figure blinks and moves its arms); no sitting or dancing rows. The button plays that one for three seconds through the scene's action helper, as the 2014 actions went (the room is told: `sendAction`). RECONSTRUCTED: one action, no panel |
| 地图, compass of the plate | works: the world map (see below) |
| 人物 | works: REBUILT, the 个人信息 card (no copy and no picture of the 2014 card was found, so it is drawn in the look of the 2014 bag): the player's figure and name, 奥奇号, 战斗力, the 精灵 and the highest level, the days played, VIP, 金币 and 钻石; buttons to 我的精灵, 我的小屋, 换装; update 17: the 物品栏 (a tab beside 资料): the player's things by kind, 道具 (精灵球, 精灵道具, 战斗道具), 收集品 (what was gathered, quest items), 家园 (seeds, crops, furniture) and 精灵蛋, as pictures with their amounts, the name and description on the pointer (RECONSTRUCTED after the later card's 物品 page) |
| 换装 | works: REBUILT (the 2014 card held the player's clothes; the CDN's 换装 is the later 试衣间, a shop's fitting room): the figure as it will be, the clothes the player has (15 a page, those worn marked; the figure's own parts left out), a click puts one on (what it covers comes off) or takes it off, 保存 puts them on (the server's `3_0_3`; the room sees the new clothes), 还原. The clothes worn are the player's own (a new player's starting set); the 工具箱 gives others by number |
| 精灵副本 (pet dungeons) | works | the dungeon panel (`petfb/petfbservice`, with its later resource files) opens from the doors of the six 2014 dungeon scenes' hosts (风铃路口 童年幻境, 蓝龙湾 蓝龙神庙, 流星草原 草原迷宫, 末日山 炽焰溶洞, 落泪崖 闪电遗迹, 天地一半 镜花水月: `mmo.revival.SceneDoors2014`, round places to click at the 2014 configuration's arrow points). The server (`petfb.ts`, the 31 levels of `data/petfb2014.json` from the client's FBPetConfig) answers the panel, joining (3 fights a day, 5 钻石 for more), the fights (levels by the dungeon's recommended power), the reward and the sweeps. Played through in the browser: 童年幻境1's three 精灵 one after another in its scene (the scene widens for each, as the module sets it), the 战斗胜利 panel (score and stars), the chest and its 小经验果, the level's three stars and 扫荡 (战利品). The dungeons' 精灵 wear their scene figures (`skin/a020<race>`, files of January 2014: 40 of them were not in the game files, and those 精灵 stood unseen; the wild 精灵 of the scenes that use them show again too) |
| 精灵 | works: REBUILT, the 2014 精灵背包 (no copy and no screenshot of the whole bag survives; the 2014 奥奇指引 book shows its parts, and its buttons are the book's own pictures): the row of the bag's 精灵 as orange balls (head, level, name, health; the 出阵 tag on those placed on the current formation, 战术, the ones that fight: update 17), 全体恢复, the card of the chosen 精灵 (figure, gender, name, 系别 tag) with 锻炼 / 入库 / 跟随 / 坐骑 / 道具, its numbers (详细资料: the later info panel; 设为首发), and the grid of items for 精灵: an item is used after the item-use table's question (确定 / 取消), and the item-use service shows what it did (experience, level up, evolution; the 50级经验果 raises a 精灵 under 50 to 50). The bag is a window of the dialog manager, as the game's panels are |
| 战术 | works, in the later panel (the 2014 one is lost): 竞技战术 / BOSS战术, the 2014 formations (格挡阵 learned, 智慧阵 and 奇迹阵 not yet), the 精灵 on the 3×3 grid and the bag beside it, 全员战力; the server keeps the formations. The later panel's parts of later years (英雄技, 灵骑) show empty. It needed the signals of the Ash framework (a small stand-in, `ash.signals`) |
| 好友 | works: the friend panel (empty: 单机模式 has no other players) |
| 小屋 | works: the player's house (its 2014 furniture placed, 家具摆设, rooms), the house bar of the four NPC houses (林林奇, 诗诗, 乐乐, 咚咚), visiting them; the 农场 (farm) with its first-visit lesson, its present of seeds, planting, picking, weeding, the friends' ranking (the player alone) |
| 商城 | works: REBUILT, the 2014 奥奇商城 around its surviving 2014 pieces: the 2014 rolling ad (最强推荐) and the 64 item panels of 2014 (the suits, the 精灵 eggs, the 礼包) on its 推荐 page, and shelves of the goods sold for 钻石 whose pictures are of 2014 (礼包 261, 服装 94 suits and 648 clothes, 精灵 84 eggs, 道具 282); buying opens the 2014 buy panel and is kept by the server (钻石 come from the 工具箱: the revival has no top-up; the client counts the 2014 钻石, money 2, as its own: the live money service counted only the two later kinds); the shops of the scenes buy for 金币 the same way |
| 能量 | works: the energy panel (a later design) |
| 周刊 (book) | works: the 2014 issue, 奥奇快报第127期 (its four pages of 29 September 2014) |
| 奥奇指引 (star) | works: its 2013 panel (奥奇攻略: recommended 精灵, the player's battle power) |
| VIP badge | works: grey unless the player is a VIP; a VIP's click opens the VIP handbook (VIP特权: REBUILT window, the 2014 pages), a non-VIP's says that the page's 工具箱 makes one a VIP for testing |
| VIP | works for testing: the 2014 game sold VIP on the official site; the 工具箱 makes the player a VIP of a level for a year (the level table of 2014 is lost: 1–9 as the later code knows). The game then knows them as one: their standing (`21_1`, at each scene's start), their name in VIP colours for the room (the user variable `mtype`), their card (`17_0`), the VIP badge in colour; the game's "you are a VIP" panel (`21_3`) is not shown, its only copy is of 2026 |
| Activity icons (`CommonHud`, `baseservice/iconservice`) | REBUILT: kept off the bars (the player's choice); the top-right row is 精灵图鉴, 王者之路, 任务 (see above) |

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

Update 15 searched the official site's articles of 2012–2014 (1,550 news, guides and tips of
`aoqi.100bt.com`, 6,800 of their pictures) for the town: 商业街 of 2012–2013 shows its own picture
(家具店, 服装店 and 道具店 side by side behind a square), but only darkened behind a talk box
(`gonglue/48971.html`, November 2012) or decorated for the New Year at 500 pixels wide
(`gonglue/68665.html`, February 2013); 中心大道 of early 2013 only under snow (`gonglue/64404.html`).
None is clean enough to put back as a backdrop, so these scenes keep their later pictures.

A clean picture of one of them (a 2012–2014 screenshot without panels) can be added to
`tools/data/scene-art-2014.json` (`docs/DEVELOPMENT.md`).

## The world map

The 世界地图 button of the page opens the world map. The 2014 map is lost; the live one
(`map/map_service`, rebuilt with patches; `map/map_resource` and its parts as later copies)
shows the world of later years. What the rebuilt map does with it:

* **Areas.** Of the live map's 21 areas, 12 have places of 2012–2015 (竞技空间, 冰火迷城, 召唤师大陆,
  万里龙城, 精灵乐园, 奇迹之地, 清涧森林, 灵界圣域, 宝石群岛, 雷霆大陆, 天际尽头, 星神系). The other nine
  (命运长街, 万灵世界, 异形之界, 奇迹领域, 百慕大峡谷, 寰之始源, 虚构神国, 亚特兰蒂斯, 天启山麓) are hidden
  with their names; their islands stay, as they are painted in the map's picture.
* **Tips.** The map reads its tips from the configuration library (`tipsresource`), which the
  2014 configuration lacks: every tip was an empty panel and no area knew its places. The tips
  are now the live configuration's, cut to 2012–2015 (`tools/gen_maptips2015.py` writes
  `mmo.revival.MapTips2015`): each area's tip shows six of its places with their icons
  (37 icons more are taken from the CDN for them), without the later hot 精灵 and weekly scenes.
* **Places.** In an area, a place the configuration does not know is hidden, and so is its name
  plate (`MapPlaces2014.hideNamesOf`: the area's picture holds the plates apart from the places'
  buttons; a plate goes with the button whose box holds it, else the nearest). Five areas that
  did not open (their files were never taken: 清涧森林, 星神系, 灵界圣域, 冰火迷城, 天际尽头) open, and
  召唤师大陆, whose 光明坛 the area adds to its picture, no longer stops on the later loader's empty
  `SceneDomain`.
* **Bar.** The 2014 manifest names no `map/common_icon`: the bar of common places was part of the
  2014 `map_resource`, which is lost. Its nearest surviving picture is the world map of January
  2013 on the official site (`aoqi.100bt.com/xinde/1358233228967_.jpg`, Wayback Machine), so the
  rebuilt map shows that bar (nine places on two rows) in place of the live one (seven places, one
  of later years, and the later hot and weekly icons): `tools/make_map_bar2013.py` cuts it out at
  build time. In the picture the player stood in VIP殿堂 and the "you are here" head covered it: the
  head is painted out, the hall under it drawn again (RECONSTRUCTED: the crystal spire whose top
  shows above the head, carried down to a white hall with a door; the painting out alone left a
  pale blot) and the plate's name written again. `mmo.revival.MapPlaces2014` puts a hit area on
  each bubble; the picture itself takes no clicks (its box covered the lower part of 竞技空间).
* The recent places (`最近去过的地方`) are kept by `ConfigCompat`; the 精灵 search lists none (the
  精灵 dictionary needs a later data library).

Area maps of the time survive on the CDN, but are not used: `map/area_resource.swf` (9 January
2014: ten areas, 冰火之山, 雷霆大陆, 心之圣城's, 无尽沙漠, 宝石群岛, 青青草原, 竞技空间, 密林湖畔, 万里龙城,
奥奇乐园, in one file) and `map/area/area_resource_{icefire,desert,grassland,milinhupan,heartarea}.swf`
(December 2014 and February 2015). The live map has no areas of those names (青青草原 and 密林湖畔
became 清涧森林, 无尽沙漠 went into 冰火迷城), and the January 2014 maps lack the places added later in
2014 (英雄岛, 圣王殿堂, 灵风之巅 …) and in 2015, which the later maps show.

## Boot time and a long session

Measured in the automated browser (headless Chrome on this 2-core machine, the page without
`?verbose=1`, a player who has finished the newbie quests): from the page opening to the first
scene being ready took about 170 s before update 12 and takes about 40–50 s now.

- The 76 files of `<play>` were loaded one after another, and each waited about 0.65 s for the
  one before it to be made (50 s in all). The live boot loads them not in order
  (`CustomLoader(NORMAL, false)`: the scheduler loads several at once); so does the rebuilt one
  now (about 11 s).
- The boot waited the full wait (6 s in the page) for every service that never said it was
  ready. Most of them waited for an answer that was never asked for: the live boot asks for
  the rows of the live configuration's `<serverInfo>` before the services start and keeps the
  answers for them (`PreGetServerInfo`); the rebuilt boot asked for 8 of the 25. It asks for all
  25 now, and the server answers the ones it did not (`17_13`, `76_A`, `2_1_K`, `11_1`, `2_0_1`,
  `27_1`, `3_4_0`, `60_A`, `111_2`, and the gift check `33_3`). The VIP service waited for the
  year-VIP service, which the 2014 table does not have (a stand-in now, `YearPay`), and 精灵印象
  for its board file (fetched). A service the table lacks (`TreasurePetFollowService`,
  `FamilyTaskService`, `VipInviteService`: 2014 services the later code no longer has) or whose
  start throws is passed over at once; a service the container started already (its builder
  starts an `IDownloadInitService`) is not started a second time.
- `<concurrentservice>` went one after another too; the services start together now, and the
  wait for each starts when its module has come. `<sceneInitService>` start together and nothing
  waits for them (as the 2014 SceneInit service gets them).
- Every frame between the game and the server was formatted as hex and text and kept (up to
  6,250 of them, hundreds of MB in a long session: the browser grew slow late in the scene
  visits). The page keeps none now unless it is opened with `?verbose=1`.
- A scene script left out (not ready in 8 s, or its start threw) stayed on the list the scene
  waits for when other scripts were still queued (the scene's "all scripts in" never came), and
  was never disposed (its listeners and timers piled up with every scene). Both are fixed
  (`tools/data/module-patches.json`, `InteractService`).
- The service worker keeps each game file it fetched (Cache Storage, by the file's version that
  `files/index.json` gives) and the file list (by its revision, which `config.js` gives): a
  file is fetched once until a build changes it, and the 1 MB list is not fetched again when
  the browser restarts the worker. On a local server this changes little; on a remote host
  every file was a round trip before.
- Left: the game's own parse of the later modules (6.6 MB of bytecode in `<play>`, 4,613 classes
  in `library/interfaces`) and, in this test machine, Chrome drawing without a GPU. Four
  `<concurrentservice>` (WildPetService, NpcService, RobotIconService, TalkService) load files
  of their own after their module and often take more than the 6 s; they are started all the
  same and the boot goes on. One error is still logged at boot: the 2014 loader's scheduler
  (`ResScheduler.onLoadComplete`, #1009) when a load it preempted for a more urgent one
  completes after all.

## The services the 2014 configuration starts

"Its file": `2014` the original, `later` a later copy (the date it was uploaded), `rebuilt`
classes compiled into `library/interfaces.swf`, `stand-in` a class of `library/interfaces` in
place of the later module, `missing` not on the CDN. "Boot now" is what the automated boot
(`npm run e2e -- --login --seconds 120 --query "verbose=1&bootwait=400"`) logged before update 12
(the boot asks for the start-up answers since then: see "Boot time");
`tools/boot_report.py` writes the table from its console. Of the 113: 12 ready, 90 started late
(the boot waits 0.4 s for each in the automated run, 6 s in the page, and starts a service when
its module comes), 8 waiting for answers the server does not give yet, 3 stopped on an error
(the quest extensions want the quest list, `task/taskdefines`, and the scene scripts' service
stops on a call: steps 3 and 7 of the world's plan; a family service of later years).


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
| MoneyService | `material/materialservice` | rebuilt (live classes) | ready |
| PetHatch | `pethatch/pethatch_service` | later 2025-07 | started late (its module came after the boot went on) |
| VipGiftService | `vipgift/vipgift` | later 2025-07 | started late (its module came after the boot went on) |
| RobotAssistService | `robot/robotassistservice` | later 2026-11 | started late (its module came after the boot went on) |
| RobotDataService | `robot/robotdataservice` | later 2026-04 | started late (its module came after the boot went on) |
| BuddyService | `buddy/buddy` | later 2026-11 | started late (its module came after the boot went on) |
| TitleService | `title/titleservice` | later 2025-11 | started late (its module came after the boot went on) |
| NpcBuddy | `npcbuddy/npcbuddy` | later 2024-08 | ready (its data, 30_1 and 30_1_1, asked at the boot as the live configuration's `<serverInfo>` says) |
| GatherService | `gather/gather` | later 2024-04 | waits (no answer it reads yet) |
| TreasurePetFollowService | `—` | not in the live table | waits (no answer it reads yet) |
| PlayerMoveStateService | `playermovestate/playermovestate` | 2014 2014-01 | waits (no answer it reads yet) |
| RideService | `ridev2/ridev2` | later 2026-12 | started late (its module came after the boot went on) |
| MasterService | `newmaster/newmasterservice` | later 2024-04 | started late (its module came after the boot went on) |
| Transfiguration | `transfiguration/transfiguration` | later 2016-08 | started late (its module came after the boot went on) |
| ShoppingPointService | `shoppingpoint/shoppingpointservice` | later 2025-01 | waits (no answer it reads yet) |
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
| ArenaService | `arena/arenaservice` | later 2025-07 | started late (its module came after the boot went on); the module the 2014 configuration names, which still holds the arena of before June 2019 and picks it by the date |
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
| ShootCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PlantService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| DiscountCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| PlantSeedService | `material/materialservice` | rebuilt (live classes) | waits (no answer it reads yet) |
| PlantItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FishService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| GuardStoneService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FishItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| MoodCardService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FlowerService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| FossilService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| AntiqueService | `material/materialservice` | rebuilt (live classes) | ready |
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
| QuestionBankService | `questionbank/questionbank` | later 2025-12 | started late (its module came after the boot went on) |
| FamilyTaskService | `—` | not in the live table | waits (no answer it reads yet) |
| FamilyTalkService | `familytalk/familytalk` | later 2017-06 | started late (its module came after the boot went on) |
| InteractHelper | `interact/interacthelper` | later 2026-05 | ready |
| RiddlingPetService | `riddlingpet/riddlingpetservice` | later 2024-06 | started late (its module came after the boot went on) |
| FlyService | `fly/fly` | later 2019-07 | waits (no answer it reads yet) |
| MasterItemService | `material/materialservice` | rebuilt (live classes) | ready |
| SuperStarService | `superstar/superstar_service` | later 2026-11 | started late (its module came after the boot went on) |
| BudDomainItemService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| RandomGuardStoneService | `material/materialservice` | rebuilt (live classes) | started late (its module came after the boot went on) |
| TeamService | `team/teamservice` | later 2025-12 | started late (its module came after the boot went on) |
| XiuNuoCombineService | `newactivityext/newact20140919/xiunuocombine/xiunuocombine` | later 2024-10 | started late (its module came after the boot went on) |
| ChatService | `chatv2/chatservicev2` | later 2026-12 | started late (its module came after the boot went on) |
| FaceService | `baseservice/face` | later 2024-01 | started late (its module came after the boot went on) |
| NickNameCard | `nicknamecard/nicknamecardservice` | later 2026-12 | started late (its module came after the boot went on) |
| NewActivityService | `newactivity/newactivityservice` | later 2026-12 | started late (its module came after the boot went on) |
| PrettyImpressService | `prettyimpress/prettyimpressservice` | later 2026-06 | started late (its module came after the boot went on) |
| CampFightService | `campfight/campfightservice` | 2014 2014-09 | ready |

### `<sceneInitService>` (when the first room is about to be shown, as the game's SceneInit starts them)

| Service | Module | Its file | Boot now |
| --- | --- | --- | --- |
| MessageBox | `messagebox/messagebox` | later 2026-05 | started late (its module came after the boot went on) |
| MoneyCatService | `moneycat/moneycat` | later 2024-06 | started late (its module came after the boot went on) |
| DoubleExchange | `interactext/activity20140613/doubleexchange/doubleexchange` | later 2016-06 | started late (its module came after the boot went on) |
| FamilyMonster | `familymonster/service/familymonster` | later 2016-06 | started late (its module came after the boot went on) |
| CommonHud | `commonhud/commonhud` | later 2026-11 | ready |
| MarqueeService | `baseservice/marquee` | later 2026-02 | started late (its module came after the boot went on) |
| SecretStore | `secretstore/secretstore` | later 2023-06 | started late (its module came after the boot went on) |
| VipInviteService | `—` | not in the live table | waits (no answer it reads yet) |
| FamilyHegemony | `familyhegemony/familyhegemony` | later 2024-04 | ready (it reads the room it starts in: started before the first room, it threw) |
| ClothesEffectService | `clotheseffect/clotheseffect` | 2014 2014-07 | started late (its module came after the boot went on) |
| DragonSoulService | `dragonsoul/dragonsoulservice` | later 2024-08 | started late (its module came after the boot went on) |
| PetFBService | `petfb/petfbservice` | later 2024-04 | started late (its module came after the boot went on) |
| AuctionService | `auction/auctionservice` | later 2023-08 | started late (its module came after the boot went on) |
| PreLoadService | `preload/preloadservice` | later 2017-12 | started late (its module came after the boot went on) |
| NewStarWarshipService | `newstarwarship/newstarwarshipservice` | later 2015-03 | started late (its module came after the boot went on) |
| GoldDiamondClubService | `golddiamondclub/golddiamondclubservice` | later 2017-09 | started late (its module came after the boot went on) |
| PetCollection | `petcollectionv4/petcollection` | later 2026-12 | ready |
| OnePieceService | `onepiece/onepiece` | later 2025-04 | started late (its module came after the boot went on) |
| StarGodService | `stargodv3/stargodservice` | later 2026-12 | started late (its module came after the boot went on) |
| PetParkService | `petpark/petparkservice` | later 2025-01 | started late (its module came after the boot went on) |
| CampWarService | `campwar/campwar_service` | later 2014-01 | started late (its module came after the boot went on) |
| WarGodTest | `wargodtest/wargodtest_service` | later 2023-08 | started late (its module came after the boot went on) |
| DreamTeam | `dreamteam/dreamteam` | later 2025-04 | ready |

## 精灵 of 2012–2015

Every 精灵 that the 2014 game could show is in the battles and the 工具箱, and those of 2015: 2,261 of
the 9,459 of the live pet dictionary (1,884 of 2012–2014, 377 of 2015) (`pet/petdictionarydata.swf`, which lists every 精灵 up to 2026). Which of
them were in the game by the end of 2014 is read from the files (`tools/gen_pets2014.py`): the
date of every one of the 9,459 battle figures was asked of the CDN (`battleaction/action<id>.swf`,
`tools/live_archive.py head`), and a 精灵 counts when

- its battle figure was uploaded before 2015 (1,849: the weekly new 精灵 up to 吉吉羊 of
  30 December 2014, and their special forms), or
- its figure was uploaded again later but its 精灵 icon (`peticon/peticon<id>.swf`) is a file of
  before 2015 (35: 诺亚, 修尔, 帝释天, 英雄阿瑞斯, 神魔·修诺 …; their figures are later copies), or
- it is a wild 精灵 of the 2014 configuration.

The dictionary's own numbers (`dictionaryId`) follow the weekly releases, which confirms the
cut: the last 精灵 numbered before 2015 is 吉吉羊 (1524). Left out: 精灵 whose figure the CDN no
longer has (1,273 of all, 495 of them numbered like 2012–2014 ones: NPC-only and event forms such
as 九仔, 南瓜幽灵, 小诺老爸), and those whose figure and icon are both of later years. Each one's
skill effects (`battleeffect/effect<skill>.swf` of its normal and unique skill) are in `game/`
(of 2014 where the CDN still has the 2014 file, else a later copy); a figure's buff pictures and
its unique skill's movie (`battlemovie/`) are fetched where they survive, and a battle goes on
without one that is lost.

The 精灵 of 2015 (377, the battles' `year: 2015`) are those whose battle figure was uploaded in
2015, or whose 图鉴 number is one of 2015's weekly releases: 君焰 (1525, 8 January 2015) to
魂斗罗 (1797, 30 December 2015); 梵星 (1798) came on 7 January 2016. Four of these have only a
figure uploaded again later (日炎·炽朱雀, 星芒·玉麒麟, 神灵玄皇, 小太子). Their figures, 精灵
icons, skill effects and the unique skills' movies that survive are later copies in `game/` (1,420
files; `tools/gen_pets2014.py --until 2015`). They fight in the battles and the 沙盒 and come from
the 工具箱; the 2014 configuration's scenes have no wild ones of them.

## The 2014 content that survives

Files uploaded before 2015 that the CDN still serves (18,533, 1,665 MB, `docs/ARCHIVE.md`; with those of 2015 and the update 15 search, 23,917 files, 2,103 MB), by
what they are. They need the services above (and the server's answers) before they can be shown.

| Content | 2014 files | Needs |
| --- | --: | --- |
| 交互 scripts of NPCs and activities and their resources (`interactext/`) | 1,631 | InteractService, InteractHelper, NpcService; the scenes |
| Battle effects, actions, buffs, movies and backgrounds (`battleeffect/`, `battleaction/`, `battlebuffer/`, `battlemovie/`, `battlebg/`) | 7,044 | used by the battles (above): the battle figures and skill effects of the 1,884 精灵 of 2012–2014 (those of the 精灵 of 2015 are later copies) |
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
`node server/test/e2e/scenes2014.mjs --map`, `node server/test/e2e/hud2014.mjs`); the tables above
are regenerated from them (`tools/boot_report.py`, `tools/scene_report.py`).

1. **Every boot service ready.** For each of the 113: read what its init waits for (the later
   module's code) and answer it in the server with the values of a new player; fix what stops on
   an error (the boot table above lists those still late or failing).
2. **The control bar's panels** (table "The 2014 interface"): done but for 动作 (no 2014 actions
   survive); 战术 opens in the later panel since update 06.
3. **The scenes that stop half way** (table above): each needs a later service whose module
   does not load yet or an answer of the server.
4. **精灵 of 2012–2015** (section below): every 精灵 of those years in the battles and the
   工具箱, with its figure, skills and effects (those of 2015 added in update 10).
5. **The world's life**: NPCs, wild 精灵, 任务, 家园 and NPC houses, activities, mini-games (next
   section, in its order).
6. **Saves**: export and import, as in aola-revival.
7. **More 2014 scene pictures**: a clean 2012–2014 screenshot of each scene of the town
   (中心大道, 商业街 …) would let `tools/restore_scene_art.py` put it back like 奥奇广场.

## Plan: the world's life (NPCs, wild 精灵, 任务, 家园 and NPC houses, activities, mini-games)

The scenes open, battles work and the control bar's buttons open their panels; what the 2014 world
still lacks is what lived in it. This plan lists, from the 2014 files themselves, everything of
that kind the game had in September 2014, and the steps to bring each back. It is worked through
in the order below, one part at a time; each part ends with an automated run that shows it
(a test under `server/test/`, an e2e run under `server/test/e2e/`) and its row in "Now" updated.

Where it stands (update 05): all nine parts are in the game as the rows of "Now" describe — the
NPCs with their talk and menus, the wild 精灵 (with the rare ones at their dates), the quests and
the newbie quests, the 小屋, the 农场, the four NPC houses, the scene scripts, the activities (their
things in the scenes, their HUD icons and panels), the mini-games, 王者之路, and the start screen's
three 角色 with the choice of boy or girl. Still to do: the rewards of most activities and scene
scripts (their requests get empty answers of the right shape; 满级龙凤签到送, 1钻经验步步高 and
功夫道 are written out), and the 7 scene scripts that stop on an error.

Update 06: the 7 scene scripts start; the 农场's fields are drawn and take seeds; 战术 opens; 圣灵系列
精灵's 卡之灵 gives its 精灵 and gifts; the GitHub workflow is on the current actions and pushes the whole
site to the `gh-pages` branch. Still to do: the
rewards of the other activities and scene scripts, one at a time from their code (the 2014 server's
rules are lost); 动作 (no 2014 actions survive); the later services the boot starts whose answers
still throw (会员俱乐部 109_1, 机器人助手 88_66_0, 家族怪兽 7_10_9, a 2017 activity): not of 2014.

### The sources

| What | 2014 source (survives) | Size |
| --- | --- | --- |
| NPCs: who they are | `config/config.swf?140929` → `NpcConfig` `<npcmap>` | 454 NPCs (id, name) |
| NPCs: where they stand | `NpcConfig` `<scenenpc>`: scene, NPC, x, y, `type` (`scene`: always there; `task`: there while a quest needs them), `v` | 781 places in 163 scenes (45 `scene`, 736 `task`) |
| NPCs: what they say | `NpcConfig` `<defaulttalk>` (lines by NPC, with the face to show) and `<npcmenu>` (an NPC's menu: 阵型学习, 选购服装, 物品回收 …) | 86 talks (128 lines), 19 menus (48 choices) |
| NPCs: their pictures | `npcview/npc<id>.swf` | 414 files of 2014 |
| Wild 精灵 | `DocClass__wpconfigXml` `<locations>` (where they stand), `<wildinfos>` (scene, how many at once, each fight's 精灵, level, chance), `<rareinfos>` (rare ones at set dates and hours) | 73 scenes of places, 83 scenes of 精灵, 3 rare ones |
| 任务 (quests) | works | the 2014 quest panel 奥奇任务 (`taskpanel/taskpanel_res` of January 2014: its art and its whole code, the list and the page setter; only its service is lost: REBUILT, `taskpanel/taskpanel2014`, which loads it and puts it up): one list with two groups, 本周热点 (the quests that can be begun and those under way) and 冒险推荐 (the same and those finished this week), each row with its icon (`taskpanelicon/`) and its mark (new!, 进行中, 完成); a click shows the quest's page of 2014 (`taskpanelbg/`, `taskpanelres/tp*`: the story, the reward, 现在就去, and for a quest under way its steps, page by page); the panel opens on the 2014 picture 最精彩的故事! (`taskpanel/taskpaneldefaultbg`). Which quests are listed is the 2014 code's choice (a quest with a chapter, not daily, on; the chapters of the quests of 2012–2014 RECONSTRUCTED from the live list, `tools/gen_taskdefines2014.py`). The 576 quests of 2012–2014 (the live quest list cut to them, with the newbie quests 0 and 1 of 2012: `task/taskdefines` REBUILT), their 254 scripts (`taskext/`: 130 of 2014 from the CDN, 22 later copies, 2 REBUILT). The server keeps each player's quests: opening (the ones that open by themselves too), steps, finishing with a reward (RECONSTRUCTED: 金币; the newbie quests' 精灵), the steps the server checks (beating, catching 精灵, a quest's opponents). The newbie quests are those of 2012, REBUILT after the 2012 walkthrough (aoqi.100bt.com/gonglue/22580.html: its flow, its pictures and the first lines of its talks; the scripts of 2012–2014 are lost, the CDN keeps only the rewrite of 2016), with the quest's own tip panels that survive (`tasktips/tasktips0` of 2014, `tasktips1` a copy of May 2015 of the tips of before 2016): a new player starts with no 精灵 in the 精灵中心's copy; 乐飞 welcomes them and they choose 小酷, 小爆 or 小蓝 ("选择属于你的精灵吧!", the 2012 picture: the three standing on magic circles of their colours over the room's light-blue pad with its glowing ring, the room not darkened, the title in yellow-to-orange letters with 精灵 in blue; the one clicked gets the card of the picture on the pad: an orange band with a flame and its name, its figure on a faint magic circle, the dictionary's words, 就选它啦); 乐飞 sends them to buy 精灵球 (林林奇's tip, GO to the 道具店's copy); 林林奇's counter (初级精灵球 200 金币, 高级 500, "购买一个 精灵球"); 乐飞's tip; the catching lesson: a fight with a 小土猪 in the 精灵中心, caught for the ball; 格兰特's tip; his 战术 lesson (the 战术 button, the 小土猪 and a free cell of the grid, the close button) and a practice fight; 乐乐's tip; the 魔术之泉 of the 精灵医院's copy ("点击进行 补血"); 乐乐 gives 小迈 ("我们一起去冒险吧!"), and the player goes on in the 精灵医院. The pointers are drawn in the look of the 2012 pictures (`mmo.revival.newbie2012`). The other lines of the talks are written for this game. A player who had begun the 2016 copies has them ended where they were |
| 家园: the player's 小屋 (house) | the 2014 table's house services (`house/houseservice`, `furnituredecorator`, `houseinterfaceservice`, `cleanrubbishservice`, `pettrainingservice`: live copies), the houses `furniture/b<n>.swf` (live copies), furniture (`material` type 2) and the furniture shops (家具店 and its three floors, 家具山: scenes of 2014) | the `home` scene |
| 家园: the 农场 (farm) | `farm/` modules of 2014 (`farmservice`, `farminterface`, `farmplant`, `farmvisit`, `farmshop_res`, `farmbulletin_res` …, files of 2014 in the manifest; live copies), seeds and crops in the 2014 `bconfig` (`farm_*_seeds`, `farmguard`) | the `farm` scene |
| NPC houses | the four NPC houses of the 2014 configuration: `npchouse2` 林林奇的小屋, `npchouse3` 乐乐的小屋, `npchouse52` 诗诗的小屋, `npchouse174` 咚咚的小屋 (`scene/npchouse/`, files in `game/`) | 4 scenes |
| Scene scripts (交互) | `DocClass__iconfigXml`: for each scene, the scripts it runs (`interactext/…`, `stock/stockservice` …) | 395 scripts (328 files) in 222 scenes; 193 of the files are in the archive |
| Activities | `DocClass_newactivityconfig` (the activities of the season: `newactivityext/newact2014…/…`), `DocClass_newactivitysceneobjectconfig` (their things standing in the scenes, with the point, layer and tip) | 72 activities; 50 scene things in 31 scenes |
| Mini-games | `bconfig` `<gameking>`: 10 games, each with the scene it stands in (光之修炼 zuma, 摘星高手, 飞天杰伦, 绝绝闯天关, 冲上云霄, 飞人跨栏, 极限滑板, 精灵密码, 精灵连连看, 果宝爱吃豆); the game files `game/*.swf` (9 in the 2014 manifest) | 10 games |

### Order of work

Each step names what the client asks (read from the later module that does it, decompiled into
`dec/later-mods/`), what the server answers (`server/src/game/sfs2014/`), and what shows it works.

1. **NPCs in the scenes.** `NpcService` (live module, in the boot) places NPCs from the
   configuration's `<scenenpc>`. Make it start (it is passed over in the boot now: find what it
   waits for), then: the `scene` NPCs stand in their scenes with their `npcview` pictures; a
   click shows their `<defaulttalk>` lines; NPCs with a `<npcmenu>` show its choices, each
   opening its service (阵型学习 → the 战术 study panel, 选购服装 → the clothes shop, 物品回收 …;
   a choice whose service is missing says so). `task` NPCs appear when step 3 needs them.
   Shown by: an e2e run visiting the 45 scenes with `scene` NPCs, a picture of each, clicking one
   NPC in each.
2. **Wild 精灵, completely.** Today the 81 scenes of `wildinfos` have their fights and clicking
   a wild 精灵 fights it. Still to do: `num` at once and their `locations` points (the server
   tells the client which stand where), the chance `p` of each, the rare ones (`rareinfos`, by
   date and hour of the player's clock), catching (the battle's 捕捉 with 精灵球, the caught 精灵
   into the bag, or the warehouse when the bag is full), the experience and the level gained by
   the fighting 精灵 (the pet dictionary's experience table), evolution at its level, skills
   learnt by level, and the 精灵 bag's numbers (hp after a fight, healing at 精灵中心 / the
   魔法泉水). Shown by: server tests per rule, an e2e run catching a 精灵 and seeing it in 精灵.
3. **任务.** `TaskService` and `TaskExtManager` (live modules, boot). The quest list: take from
   the live `task/taskdefines` the quests that the 2014 files have (their `taskext` module or
   panel of 2014), in their 2014 order; the newbie quest chain first (it introduces the first
   精灵, catching, the formations, the hospital; since update 10 the quests of 2012, rebuilt). Server: the player's quests (accepted, step, done), their rewards
   (items, 奥币, experience, 精灵). Each quest's script is its `taskext` module of 2014 (or the
   live copy when the 2014 one is lost). Shown by: tests of the quest state, an e2e run doing
   the newbie chain.
4. **家园: the 小屋.** The house loads now as far as its scene (`house/housefurnitureservice` is
   rebuilt so that it finds its house classes); next: the server's house (`26_1` the furniture
   placed, `26_1_2` the rooms, `26_4` entering), the furniture bag, placing and moving furniture,
   the furniture shops (家具店 …) selling the 2014 furniture, visits. Shown by: an e2e run
   entering the 小屋, buying a piece in 家具店 and placing it.
5. **家园: the 农场.** The farm modules (`farm/`): the field, seeds from the farm shop, growing
   by the player's clock, harvest into the bag, the farm guards of `bconfig`. Shown by: an e2e
   run planting and, with the clock moved on, harvesting.
6. **NPC houses.** The four scenes open already as scenes; their NPCs (step 1), their scene
   scripts (step 7) and their furniture (they are houses built like the player's: the house
   services of step 4 draw them). Shown by: a picture of each with its owner standing in it.
7. **Scene scripts (交互).** Each scene's `iconfig` scripts: `InteractService` and
   `InteractHelper` load them when the scene opens. Load the 193 surviving ones of 2014 (the 135
   lost ones are listed, the live copy used where one survives); each script's server requests
   get answers. Shown by: an e2e visit of the 222 scenes with no script error, the list of the
   scripts that need a server answer, and those answers.
8. **Activities.** `NewActivityService` (live, boot): the 72 activities of the 2014
   configuration, newest first (those of September 2014: 昵称卡, 圣龙的考验, 兑钻送海神波塞冬 …),
   their things in the scenes (`newactivitysceneobjectconfig`: 50 in 31 scenes), their panels
   (`newactivityext/`, 205 files of 2014) and their server side (rewards by the player's clock;
   anything paid with real money is shown but cannot be bought). Shown by: pictures of the scene
   things, each activity's panel opening.
9. **Mini-games.** `GameService` and the 10 games of `<gameking>`: each opens from its scene
   (`etSceneName`), plays, and its score is kept (the game king's ranking, the player alone in
   单机模式); rewards by score. Shown by: an e2e run opening each game.

Parts the control bar still lacks (`动作`) are in "The 2014 interface"; the 精灵
of 2012–2015 that are not yet in the battles are counted in "精灵 of 2012–2015".
