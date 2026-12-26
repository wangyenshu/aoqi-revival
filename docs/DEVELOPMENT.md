# Development

## Folders

| Path | What |
| --- | --- |
| `game/` | 百田's files at the URLs the 2014 client asks for (`<host>/<path>`, a version query as `%3F<version>`), with `FILES.jsonl`. Not in the repository by default: `python3 tools/fetch_game.py` downloads it |
| `rebuild/src/` | ActionScript of the rebuilt modules, one folder a module |
| `rebuild/gen/core/` | the lost libraries' classes, written by `tools/gen_core.py` from the decompiled live libraries (in the repository: rebuilding them needs the live files and the decompiler) |
| `rebuild/gen/<module>/` | the later modules rebuilt for the 2014 client, written by `tools/gen_module.py` from the decompiled live modules with the patches of `tools/data/module-patches.json`: the world map (`map/`), the 周刊 (`weekly/`), 奥奇指引 (`aoqiguide/`), the house furniture service (`housefurniture/`), the battle module (`battle/`), the scene script service (`interact/`, `interacthelper/`), the activity service (`newactivity/`), the NPC service (`npc/`); and the quest list (`taskdefines/`, `tools/gen_taskdefines2014.py`) |
| `rebuild/static/` | files the 2014 servers gave that are reconstructed (`login.9aoqi.com/start.xml`) |
| `rebuild/build/` | `setup-toolchain.sh` (Apache Royale 0.9.12, playerglobal 10.1, JPEXS FFDec), `build-swf.sh`, `as3c.sh` |
| `server/src/core/` | the emulator core: sessions, framing, AMF3, storage, the game clock, the frame recorder |
| `server/src/game/sfs2014/` | the 2014 game server |
| `server/src/browser/` | the in-page bundle (`entry.ts`), the service worker (`sw.ts`), the socket shim, IndexedDB |
| `server/test/` | the unit tests (`*.test.ts`) and the browser runs (`e2e/`, see Testing) |
| `web/` | the page (`index.html`, `boot.js`, `config.js`, `tools.js`: the 工具箱 and the 沙盒) |
| `scripts/` | `build-static.mjs` (`dist/`), `build-part.mjs` (a second site for some game folders), `serve.mjs` |
| `tools/` | the archive, generation and report tools (see Tools); `data/`: their lists and patches |

## Building

```bash
npm ci
pip install opencv-contrib-python-headless numpy pillow   # once: build:swf and restore_scene_art.py cut 2013–2014 pictures
npm run build:swf   # rebuild/out/ (logs, SWCs) and build/rebuilt/
python3 tools/restore_scene_art.py   # the 2014 backdrops of redrawn scenes, into game/ (Java, FFDec, OpenCV)
npm run build       # dist/: the page, emulator.js, sw.js, Ruffle, files/ (build/rebuilt above game/)
npm run serve       # http://127.0.0.1:8080/
```

`build:swf` compiles each module with `as3c.sh` against `playerglobal.swc`
and the SWCs of the modules before it (`rebuild/out/libswc/`): first the 2014
loader, then the libraries in the order the loader loads them. A module that
fails stops the build with its compiler log.

The page reads `config.js` fresh on each visit and asks for its scripts by the build's revision;
`scripts/serve.mjs` answers with `Cache-Control: no-cache` (as `web/_headers` asks of a host), and
`boot.js` waits for the service worker of this build to take the page over (after an update the
last build's worker served the last build's files).

## Testing

```bash
npm test            # the server's unit tests (server/test/*.test.ts)
npm run check       # type-check the server
npm run e2e -- --login
node server/test/e2e/scenes2014.mjs --map     # every scene (work/e2e-scenes/results.json), then the world map
node server/test/e2e/hud2014.mjs              # the 2014 control bar, button by button (work/e2e-hud/)
node server/test/e2e/battle2014.mjs --wild --wildclick   # the 工具箱, a 沙盒 battle, a wild 精灵 (work/e2e-battle/)
node server/test/e2e/play2014.mjs --profile /tmp/p     # a session driven by commands added to /tmp/play/cmd.txt (shot, click, goto, eval, grep …)
node server/test/e2e/play2014.mjs --manual --profile /tmp/new --query "verbose=1"   # the start screen left to the commands (角色)
```

The browser runs (`server/test/e2e/`, in headless Chrome; the first four keep their pictures and
logs under `work/`):

- `boot2014.mjs` (`npm run e2e`) boots the site: screenshots, the console, every request with its
  time.
- `scenes2014.mjs` visits every scene of the 2014 configuration (the switched-off ones too) and
  opens the world map.
- `hud2014.mjs` tries the rebuilt 2014 control bar, each button with a picture; `--at x,y` names
  what is drawn at a point.
- `battle2014.mjs` gives 精灵 with the 工具箱 and fights with the 沙盒; with `--wild --wildclick` it
  clicks a wild 精灵 of 风铃路口 (pictures of the battle, `--every`, `--lead`; `--bag` opens the page
  again and presses the game's 精灵 button).
- `play2014.mjs` is a session driven by commands added to a file (shot, click, goto, eval, grep …).

The scene visit (`scenes2014.mjs --out DIR --from N --only a,b`) keeps the console of the visit
(`DIR/console.txt`): `tools/script_report.py DIR/console.txt` lists the requests no rule answered
and the scripts that stopped, and `tools/infer_answers.py --dec <decompiled modules> --out
server/src/game/sfs2014/data/answers2014.json` works out the answers' shapes from the code of the
modules that send them; where a script still throws on the inferred shape, a shape worked out by
hand goes into `server/src/game/sfs2014/data/answers2014-manual.json` (it wins). A script that stops
on an error is logged as `scene script <file>: <message>` and its error is thrown again a moment
later, so that the console shows where it stopped (`Error in AVM2 timer callback`, with the stack).
A dungeon (fb…) or a mini-game entered by the travel bar can hold the page on its loading screen:
visit them on their own.

The automated play (`server/test/e2e/play2014.mjs`) has, besides its clicks and shots, `grept TEXT`
(console lines with the time they came), `dumpt FILE` (the whole console with times) and
`profile N FILE` (a CPU profile of N seconds: the functions that took most time). `?renderer=canvas`
(or `webgl`, `wgpu-webgl`, `webgpu`) picks Ruffle's renderer. The page's file list carries each
file's version and `config.js` its revision (`rev`): a module put into `dist/files` by hand needs
its version changed in `files/index.json` too, or the service worker keeps serving the copy it
kept.

The harness has `hover X Y` (the mouse over a stage point, for tips). The game answers the
page's `aoqiPlayer.aoqiRevivalWhatIsAt(x, y)` (what takes the mouse there) and
`aoqiRevivalDumpAt(x, y)` (every display object whose bounds hold the point, buttons and objects
that take no mouse included); with `verbose=1` the log names each HUD icon added (`hud icon: key
(tip)`, and whether it is kept off the bar).

## Tools

| Tool | What it does |
| --- | --- |
| `fetch_game.py` | downloads `game/` from the source list, each file checked by its SHA-1 (`--verify-only`, `--keep-changed`) |
| `live_archive.py` | dates the CDN's files by their `Last-Modified` and downloads them (`candidates`, `head`, `fetch`, `report`) |
| `fasthead.py`, `fastfetch.py` | `head` and `fetch` over kept-alive connections, to the CDN addresses that answer |
| `wayback.py` | lists and downloads the Wayback Machine's captures of the game's hosts |
| `make_game_root.py` | assembles `game/` and the source list from the archive, the captures and `data/later.jsonl` |
| `add_missing.py` | adds the later copies a boot asked for, or the service table needs |
| `audit_folders2014.py` | lists the names the 2014 client writes that `game/` lacks |
| `gen_update20_candidates.py` | the names update 20 asked the CDN for |
| `pack_game.py` | tar files of `game/` for a release |
| `restore_scene_art.py` | puts 2014 backdrops back into redrawn scenes (the list: `data/scene-art-2014.json`) |
| `match_scene_art.py` | matches the scenes' backdrops against 2012–2014 pictures |
| `gen_hud_mask.py` | the shapes of the 2014 control bar in the January 2014 screenshot |
| `make_map_bar2013.py` | the world map's 2013 bar of common places, cut at build time (`--make-mask` once) |
| `cut_bag2014.py` | the 2014 精灵背包's buttons, cut at build time from the 2014 奥奇指引 book |
| `api_surface.py`, `gen_core.py` | the classes the 2014 modules name, and the lost libraries' classes (`rebuild/gen/core`) |
| `gen_service_config.py` | the 2014 service table |
| `gen_standins.py` | the stand-ins of later services (`rebuild/src/interfaces/mmo/revival/standin/`) |
| `gen_module.py` | a later module, decompiled, as a module to rebuild (`rebuild/gen/<name>`, with `data/module-patches.json`) |
| `gen_fl_skins.py` | the drawn skins of the Flash components (`rebuild/src/uiskin`) |
| `gen_pets2014.py`, `gen_wild2014.py` | the server's 精灵 of 2012–2015 and the scenes' wild 精灵 (`server/src/game/sfs2014/data/`) |
| `gen_petbook2015.py` | the 精灵图鉴's list |
| `gen_petfb2014.py` | the 精灵副本 the server fights |
| `gen_taskdefines2014.py` | the quest list module and the server's quest table |
| `gen_seeds2014.py` | the farm's seeds |
| `gen_mall2014.py` | the goods of the 2014 商城 and their prices, a VIP's too (`rebuild/src/mall2014/mmo/mall2014/Goods2014.as`, `server/src/game/sfs2014/data/mall2014.json`) |
| `gen_scenes2015.py`, `gen_maptips2015.py` | the scenes of October 2014 to 2015, and the world map's tips |
| `infer_answers.py` | the shapes of the answers the scenes' scripts read, guessed from their decompiled code (`server/src/game/sfs2014/data/answers2014.json`) |
| `script_report.py` | what the scenes' scripts asked the server and where they failed, from a scene visit's console |
| `boot_report.py`, `scene_report.py` | the boot and scene tables of `docs/FEATURES.md` |
| `swfinfo.py`, `mirrorpath.py` | a SWF's dating facts (compression, version, embedded dates); an original URL's path in a mirror |
| `pages-part.yml` | the workflow of a second GitHub Pages site for some game folders (`scripts/build-part.mjs`) |

`tools/data/`: the Wayback captures (`wayback-2014.jsonl`), the source list (`game-sources.jsonl`),
the later copies used (`later.jsonl`), the later services kept (`later-services.txt`) and stood in
for (`standin-services.txt`), the patches (`core-patches.json`, `module-patches.json`), the scene
art (`scene-art-2014.json`) and the scenes of 2015 (`scenes2015.json`).

## Remaking the archive

```bash
python3 tools/live_archive.py head --candidates work/live/candidates.txt --log work/live/head.jsonl
python3 tools/live_archive.py fetch --log work/live/head.jsonl --out archive --before 2016-01-01
python3 tools/make_game_root.py --archive archive --wayback wayback
python3 tools/restore_scene_art.py           # after every make_game_root: it puts the later copies back
```

`tools/fasthead.py` and `tools/fastfetch.py` do the same as `head` and `fetch` (the same log and
index lines) over kept-alive connections, and connect only to the CDN's addresses that answer:
the CDN answers a new connection slowly and drops some of many at once, and its resolver can hand
out nodes that stopped answering. Update 20's names (`docs/ARCHIVE.md`):

```bash
python3 tools/gen_update20_candidates.py --out work/live/update20.txt
python3 tools/fasthead.py --candidates work/live/update20.txt --log work/live/head20.jsonl
python3 tools/fastfetch.py --log work/live/head20.jsonl --out archive20
```

The check of the 2014 folders lists every name the 2014 manifest and the 2014-dated files of
`game/` write that `game/` lacks; ask for them, keep the files uploaded before 2016 (and later
copies only where the 2014 copy is lost), add them to `game/`, and run it again until it finds
nothing new (update 20 took three runs):

```bash
python3 tools/audit_folders2014.py --out work/live/audit2014.txt
python3 tools/fasthead.py --candidates work/live/audit2014.txt --log work/live/head-audit.jsonl
python3 tools/fastfetch.py --log work/live/head-audit.jsonl --paths work/live/keep.txt --out archive-audit
```

The candidates were the paths of `versiondata.swf?20140930` and of the XML in
`config/config.swf?140929`, then every name the 2014-dated modules' code and the live modules'
code write (19,085 more names; 10,481 of them answer with a file uploaded before 2015). The Wayback captures (`tools/data/wayback-2014.jsonl`)
go in `wayback/<timestamp>/<host>/<path>`.

## Regenerating the lost libraries' classes

`rebuild/gen/core/` and the service table are generated and kept in the repository. To make
them again: download the live libraries (`library/interfaces`, `common`, `util`,
`socketclient`, `materialdata`, `uiskin`, `material/avatarservice`, `materialservice`,
`play.swf`) from `http://aoqi.100bt.com/play/`, decompile each of them, the live `loader.swf` and the 2014 loader with FFDec 26.4
(`-export script`, one file at a time: the older 24.x leaves methods undecompiled), then

```bash
python3 tools/api_surface.py --game game --include-later --known <class names of the decompiled libraries> --out work/api-surface.json
python3 tools/gen_service_config.py --live <live interfaces>/mmo/interfaces/ServiceConfig.as --manifest <versiondata XML> \
    --config <config XML> --out rebuild/src/interfaces/mmo/interfaces/ServiceConfig.as --interfaces work/service-interfaces.txt --game game
python3 tools/gen_core.py --api work/api-surface.json --extra … --src <each decompiled live library>/scripts … \
    --loader-src <decompiled 2014 loader>/scripts --later-loader-src <decompiled live loader>/scripts --own rebuild/src/interfaces --own rebuild/src/socketserver \
    --own rebuild/src/login --own rebuild/src/shared --own rebuild/src/play --own rebuild/src/controlbar \
    --own rebuild/src/commonhud --out rebuild/gen/core --compile
```

`--compile` builds `library/interfaces.swf` with `rebuild/build/build-core.sh` after each round
(`rebuild/out/libswc/loader.swc` must be there: run `npm run build:swf` once first).

A trap of the compiler (Apache Royale's `mxmlc`): inside a static method it compiles the class's
own name to `this`, also inside a function expression made in that method, where `this` is not
the class any more (`InteractUtil.regArrowBtns`' handler called `this.addGuideArrowByKey`: Error
#1006 when a panel's arrow button was clicked). `gen_core.py` writes such references unqualified
(`unqualify_own_class_in_static_closures`); code of our own must not name its class inside a
closure of a static method either.

The later modules rebuilt from their decompiled live copies are regenerated with `gen_module.py`
(`build-swf.sh` compiles the battle module and 奥奇指引 with `AS3C_FLAGS=-strict=false`; the
house furniture service's sources are its own with those of `house/housecommon.swf` added):

```bash
python3 tools/gen_module.py --name map --src <decompiled map_service>/scripts --lib map/map_service.swf
python3 tools/gen_module.py --name weekly --src <decompiled weekly/weekly>/scripts --lib weekly/weekly.swf
python3 tools/gen_module.py --name aoqiguide --src <decompiled aoqiguide/aoqiguideservice>/scripts --lib aoqiguide/aoqiguideservice.swf
python3 tools/gen_module.py --name housefurniture --src <decompiled house/housefurnitureservice + house/housecommon>/scripts --lib house/housefurnitureservice.swf
python3 tools/gen_module.py --name battle --src <decompiled battle>/scripts --lib battle/battle.swf
```

The drawn skins of the Flash components (`rebuild/src/uiskin`) come from `tools/gen_fl_skins.py`. A
scroll pane's own background (`ScrollPane_upSkin`) is empty: the game's scroll panes lie on their
panels' art (the NPC talk box's choices on its own panel; the later 奥奇指引 drop lists, the NPC
buddy list and the common tab frames set every part of their scroll bars but never the pane's
skin), so a drawn box there covered the talk box.

The stand-ins of later services and the server's 精灵 tables:

```bash
python3 tools/gen_standins.py            # from tools/data/standin-services.txt; then gen_service_config.py (above)
python3 tools/gen_petbook2015.py         # the 精灵图鉴's list (rebuild/src/petcollection2014/.../Races.as) from the server's table
python3 tools/gen_wild2014.py --cfg <decompiled 2014 config.swf>/binaryData
python3 tools/gen_pets2014.py --contents <decompiled pet/petdictionarydata.swf>/scripts/mmo/pet/petdictionarydata/PetDictionaryDataContents.as   # [--until 2014]
python3 tools/gen_taskdefines2014.py --src <decompiled task/taskdefines.swf>   # the quest list module and data/tasks2014.json
python3 tools/gen_seeds2014.py --src <decompiled library/materialdata.swf>/scripts/mmo/materialdata/PlantSeedData.as
```

`gen_taskdefines2014.py` writes `rebuild/gen/taskdefines/` (the quest list of 2012–2014, built as
`task/taskdefines`) and the server's quest table, with the steps and scenes of the rebuilt 2012
newbie quests (`OLD_NEWBIE_DEFINES`, `OLD_NEWBIE_TE`) and the tip that ends quest 0 (`NEWBIE_TIPS`);
their scripts are `rebuild/src/task0of2012` and `task1of2012` (built as `taskext/task0`, `task1`). The activity service (`rebuild/gen/newactivity`)
is regenerated like the other later modules (`gen_module.py --name newactivity --src <decompiled
newactivity/newactivityservice>/scripts --lib newactivity/newactivityservice.swf`; its patches leave
out the libraries its own code does not use, with `"drop": true`, and leave to the scene's own 2014
script an activity that later scene code starts by name, `SCENE_SCRIPT_ACTS`: 黄金海岸's
swimmingpool). Builds of it need `-strict=false`, as `build-swf.sh` gives it.

`gen_pets2014.py` keeps the 精灵 whose battle figure (`battleaction/action<race>`) is a 2014 file of
`game/`, or a later copy when its 精灵 icon (`peticon/peticon<race>`) is a 2014 file: run it after
`make_game_root.py`. The figures' dates come from `tools/live_archive.py head` over every 精灵 of the
dictionary. With `--until 2015` (the default) it keeps those
of 2015 too: a figure uploaded in 2015, or a 图鉴 number of 2015's weekly releases (君焰 1525 to
魂斗罗 1797); their figures, icons, skill effects and movies are later copies (`later.jsonl`).

The scenes of October 2014 to 2015 come from the live configuration (fetch
`config/config.swf`, export its binary data with FFDec):

```bash
python3 tools/gen_scenes2015.py --live <export>/7_mmo.config.DocClass__configXmlClass.bin \
    --cfg14 <decompiled 2014 config.swf>/binaryData/6_mmo.config.DocClass__configXmlClass.bin
```

It writes `rebuild/src/shared/mmo/revival/Scenes2015.as` and `tools/data/scenes2015.json`; their
scene files are in `tools/data/later.jsonl` (`tools/add_missing.py --paths`).

The world map's tips and areas (the 2014 configuration has no `tipsresource`) come from the same
export, cut to the places of 2012–2015:

```bash
python3 tools/gen_maptips2015.py --live <export>/9_mmo.config.DocClass_tipsresourceCls.bin
```

It writes `rebuild/src/shared/mmo/revival/MapTips2015.as`; the icons its tips name are in
`tools/data/later.jsonl`.

## Later copies the game asks for

The later modules ask for companion files the 2014 manifest does not name, and the service table
names modules the archive has no copy of. After a boot (`npm run e2e -- --login`), or a change of
the service table:

```bash
python3 tools/add_missing.py                # the files the boot could not load (console, requests.txt)
python3 tools/add_missing.py --services     # the service table's modules game/ lacks
python3 tools/make_game_root.py --archive archive --wayback wayback
```

Each found on the CDN is appended to `tools/data/later.jsonl` with its reason (a 503 of the CDN is
asked again; only a 404 counts as not there). `make_game_root.py` removes the files of `game/` that
no list names any more.

## Keeping the game files in a release

百田's CDN is not steady. `game/` can be kept as tar files in a release of the repository (the
workflow unpacks them before it downloads anything, then `fetch_game.py` gets only what they lack):

```bash
python3 tools/pack_game.py --out work/game-tars                  # aoqi-game-01.tar … (≤ 400 MB each) + aoqi-game-parts.txt
python3 tools/pack_game.py --out work/game-tars --changed-only   # aoqi-game-changed.tar: the Wayback captures and restored scenes only
gh release create game-files work/game-tars/aoqi-game-*.tar --title "Game files" --notes "百田's files of 2014 (see NOTICE.md)"
```

The tag is `game-files` unless the repository variable `GAME_RELEASE` names another. Anyone can
download the releases of a public repository, and these are 百田's files (`NOTICE.md`).

## Publishing

`.github/workflows/pages.yml` (run by hand: Actions → "Build and publish" → Run workflow) tests,
builds the modules and the site, and pushes `dist/` to the `gh-pages` branch as its one commit (each
run replaces it; no history is kept). GitHub Pages publishes the branch: Settings → Pages → Build and
deployment → Source: Deploy from a branch, `gh-pages`, `/ (root)` (`dist/.nojekyll` keeps Jekyll out).
The workflow writes that commit from its own checkout of `main`, so the push sends only what `main`
does not hold: the game files in `dist/` are the same blobs, and the same folders the same trees, as
`game/`'s (they are written as they are, `* -text`), so a push is the built site, about 12 MB, though
the site is about 1.8 GB.

## The 2014 look of a scene

`tools/restore_scene_art.py` builds a 960×560 backdrop from a 2012–2014 picture of a scene and puts
it into the scene file in place of the later backdrop. An entry of `tools/data/scene-art-2014.json`:

| Key | What |
| --- | --- |
| `scene`, `swf`, `bitmap` | the scene, its file under `play/`, the character id of its backdrop bitmap (`tools/swfinfo.py`, or FFDec) |
| `source` | `{"swf", "image"}` (an image inside a 2012–2014 file of `game/`) or `{"file"}` (a picture under `wayback/`), with `uploaded` and `what` |
| `to_stage` | `[dx, dy]` or `[dx, dy, scale]` from the picture to the 960×560 stage |
| `fill`, `fill_frames` | stage rectangles to paint out (players, dialogs), rectangle outlines to paint out |
| `blank` | shapes or bitmaps of the later file drawn over the backdrop that the 2014 scene did not have (lights) |

To find what the later file draws over the backdrop: `node server/test/e2e/hud2014.mjs --only star --at x,y`
writes `work/e2e-hud/at.json` (the display objects at that stage point, top first).
