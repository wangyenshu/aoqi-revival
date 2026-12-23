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
| `library/interfaces` | `mmo.interfaces.ServiceContainer` | the service container and builder of 百田's framework (the 2013 奥拉星 `library/interfaces`, whose container the 2014 loader calls the same way: `ServiceContainer.instance.tryGetService`; REVIVAL: a service the table lacks is left out with a note in the console instead of thrown, by `tryGetService`); the 2014 service table (`ServiceConfig`, 237 services); and every class of the lost libraries the 2014 modules name, with what those need (`rebuild/gen/core`, 4,469 classes, see below) |
| `library/common` | `mmo.common.DocClass` | stand-in |
| `library/socketserver` | `mmo.ServerClient` | 百田's socket library (the 2013 奥拉星 one: SmartFoxServer-style binary protocol); the salt comes from the 2014 loader (`[88]`) |
| `library/socketclient`, `material/avatarservice`, `materialservice` | as the live copies name them | stand-ins (their classes are in `library/interfaces`) |
| `library/uiskin`, `library/materialdata` | | the live copies (later copies: the UI skins and the material tables; they need nothing of the live loader) |
| `play` | `mmo.play.DocPlay` | the boot after the login (`BootLoader`): the socket client, the player's things (`3_11`, kept for the material services), the 72 files of `<play>`, the 113 services of `<service>`, `<concurrentservice>` and `<sceneInitService>` (each module downloaded first), the scene service, then the first scene. REVIVAL: a service not ready within 400 ms is passed over and started when its module comes; a service whose start asks for another one gets that one's module first (`NEEDS`: the task service needs the activity HUD); each step is logged in the page's console (`[aoqi boot]`); the page's travel bar can go to any scene and open the world map (`aoqiRevivalGoto`, `aoqiRevivalOpenMap`); for the automated runs `aoqiRevivalClosePanels` and `aoqiRevivalWhatIsAt(x, y)` (the display objects at a stage point) |
| `map/map_service` | `mmo.map.DocClass` | the world map: the live copy (the 2014 one is lost) rebuilt from its decompiled code (`tools/gen_module.py`, `rebuild/gen/map`) with the patches of `tools/data/module-patches.json`: the places of later years, which the 2014 configuration does not know, are hidden instead of stopping the map; the recent places are kept by `ConfigCompat` |
| `controlbar/controlbar` | `mmo.controlbar.DocClass` | REBUILT: the 2014 control bar (`ControlBarService`, `IControlBarService`; the 2014 module is lost, the live one is FairyGUI). Its pictures are cut at build time from a January 2014 game screenshot (image 98 of `interactext/spshieldfrog/frogcollectchipgame_res.swf`, uploaded 2014-01-09) with a mask of its parts (`rebuild/src/controlbar/art/hud2014-mask.png`, made by `tools/gen_hud_mask.py`: the bar, the place plate, the 周刊 book, the 指引 star), placed where they were (picture + (1, −6)). The bar's buttons call the services the 2014 buttons opened (表情, 聊天记录, 地图, 人物, 精灵, 战术, 好友, 小屋, 商城, 能量; 动作 says its 2014 file is lost); the chat line sends to the room (`say`) and the chat log keeps the room's messages; the plate shows the scene's name (`SceneManagerEvent.SCENE_RENDER`) and its compass opens the map |
| `commonhud/commonhud` | `mmo.commonhudv2.DocClass` | REBUILT stand-in for the activity HUD (`ICommonHud`; the 2014 module is lost, the live one is FairyGUI): the services that ask for it when they start (the task service) get it; it shows no activity icons (the 2014 list of them is lost) |
| `login/loginservice` | `mmo.login.login.DocClass` | `LoginService.startPlay()` shows the start screen (`LoginScreen`: the 2014 loader's full-screen picture, image 134 of `loader.swf?20140930`, taken at build time, and a login panel) and logs in to `127.0.0.1:9339`, zone `aoqi` |

## The emulator (server/)

`server/src/core/` is aola-revival's emulator core (sessions, framing, AMF3,
storage, clock, recorder). `server/src/game/sfs2014/` is the 2014 game:

- `protocol.ts`: the wire format. Client frames: `int32 length | u8 packet
  number | salt 0x58 | u8 type | i16 action | i32 room | fields`; server
  frames: `int32 length | u8 handler | …`, extension answers as AMF3 objects.
- `server.ts`: the world. It sends the policy file the client discards, and
  answers the zone login with `logOK` (`id`, `n`, `lastLoginTime`): a new name
  is a new player, saved under `player/<name>`. Rooms (SmartFoxServer's joinRoom,
  leaveRoom, user variables and chat), one a scene.
- `answers.ts`: the answers to the boot's requests (the server's time, the start
  info, offline mail, the player's things `3_11`, the clothes worn `3_0_1`). Any other
  request gets its command back and nothing else, so a service waiting for it goes on; it is
  logged (`sfs2014: unhandled …`). The players of a room are drawn from their user variables:
  the server sets `nn` (the name) and `avatar` (the clothes worn: none yet).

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
A few live classes are replaced by REVIVAL ones in `rebuild/src/shared`
(`mmo.region.Translator`: the text as it is; `mmo.common.ProgressFullSprite` and `Loading`: the
2014 loader shows its own pictures; `mmo.revival.ConfigCompat`: what the live engine asks the
live ConfigReader), and `tools/data/core-patches.json` points the live scene manager's calls
there. Every stub the compile loop makes is listed in `rebuild/gen/core-stubbed.log` with the
compiler's reason. The files say LATER and where they come from.

`tools/gen_service_config.py` writes the 2014 service table from the live one: the rows whose
module is in the 2014 manifest or whose service the 2014 configuration starts, and the later
services the live code standing in for lost 2014 code asks for (`tools/data/later-services.txt`:
the scene service, which gives each scene's class, and the services the scenes ask for on
entering); with `--game`, rows whose module is neither in `game/` nor rebuilt are left out (a
module that cannot be downloaded stops the loader's queue; none is now): 237 services and the
rebuilt login. Three services the 2014 configuration starts are in no live row
(`FamilyTaskService`, `TreasurePetFollowService`, `VipInviteService`).

## Scenes and the world map

The 2014 configuration lists 347 scenes in `<roomMap>` (`<r nm rm id swf desc>`); 46 more rows
are commented out there: scenes of 2012–2014 switched off by September 2014 (the islands of
梦之岛, the zodiac temples, the festival parks of the winter of 2013–2014 …). REVIVAL: the boot
adds those 45 rows back to the configuration before the first scene
(`ConfigCompat.addSwitchedOffScenes`, the same fields as the 2014 reader gives the active rows),
so every scene of 2012–2014 the 2014 client knows can be visited; the page's list marks them
(2014年已关闭). The scene files on the CDN are all exports of 2024 or later (later copies). In the live game the scene files hold the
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

The world map (`map/map_service`, rebuilt from the live copy, see the table above) loads
`map/map_resource` and its parts (`common_icon`, `area_module`, `search_group`, `hot_icon`,
`weelyscene_icon`, the area maps and the scenes' icons), all later copies: the 2014 world map is
lost. Its places of later years are hidden.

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
3. **精灵 and battles.** The 2014 `fairy/` modules survive whole; the battle
   effects, actions and buffs survive; `battle/battle` is rebuilt.
4. **Activities of 2014**, from the surviving `newactivityext/`,
   `commonhud/hudres/` and `interactext/` files.
