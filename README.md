# aoqi-revival

A reconstruction of the web game 奥奇传说 (Legend of Aoqi) as it was in autumn 2014: the release of
30 September 2014.

- The original 2014 client SWFs run in [Ruffle](https://ruffle.rs) in the browser.
- A server emulator written in TypeScript runs in the same page and answers the client with the
  2014 protocol.
- Client modules that did not survive are rebuilt in ActionScript 3 and compiled into SWFs.

The result is a static website (单机模式): the server runs in the page and progress is saved in
the browser. Nothing needs a backend.

## Status

Much of the 2014 game is playable. [docs/FEATURES.md](docs/FEATURES.md) gives the state of every
part, service and scene; below is the overview.

### Boot and login

- The 2014 boot chain comes from the Wayback Machine: `start.swf?140324`, `loader.swf?20140930`,
  `versiondata.swf?20140930`, `config.xml?20140930` and `config/config.swf?140929` load and run in
  Ruffle.
- The 2014 libraries the loader loads are lost (`library/util`, `interfaces`, `common`,
  `socketserver`, `socketclient`, `materialdata`, `uiskin`, `material/avatarservice`,
  `materialservice`) and are rebuilt (`rebuild/src/`). The service container and the socket
  library come from 百田's framework as the 2013 奥拉星 libraries have it; the others are
  stand-ins. The classes of the lost libraries that the 2014 modules use (4,613, from the live
  libraries' decompiled code, `rebuild/gen/core`) and the 2014 service table (259 services) are
  rebuilt.
- The login is rebuilt. No copy and no picture of the 2014 login screen survives
  (`login/login_res.swf?140911`), so the start screen stands on the 2014 loader's own full-screen
  picture (the dragon and 小奥奇), with a login panel in the gold frame of that loading screen.
- The login lists the 角色 kept in the browser, at most three, as the 2014 login listed the last
  three accounts: pick one, delete one, or 创建角色 with a name. Entering a 角色 logs in to the
  game server in the page with the 2014 protocol (salt `0x58`); the game then loads `play.swf`
  (rebuilt), the 2014 boot files and the services behind the 2014 loading screen. A new world's
  calendar starts on 1 October 2014.

### The world

- The first room, 奥奇广场 (`square`), opens with the player in it, and looks as it did in 2014:
  the live scene file has a picture redrawn after 2014, so its backdrop is rebuilt from a January
  2014 screenshot (`tools/restore_scene_art.py`).
- Walking and the scenes' exits work (walk into 奥奇广场's boat to reach 商业街). Each scene plays
  its 2014 music (the page's 音乐 button turns it off).
- Under the game, the page has a travel bar: 世界地图 opens the world map, and a list goes to any
  scene of 2012–2014 the 2014 configuration names: its 347 active scenes and the 45 it had switched
  off by September 2014 (梦之岛's islands, the zodiac temples, the winter parks …), opened again.
  352 of the 388 that survive open in the automated visit. The list also has the 90 scenes of
  October 2014 to the end of 2015 (万圣乐园, 冰雪乐园, 五王新春园, 梵天空间, 圣诞乐园 2015 …), all
  of which open; a mini-game's row opens the mini-game.
- The scene files survive only as exports of 2024 or later (most still with their 2012–2014
  pictures), and the world map only as its live copy (its places of later years are hidden). The
  world map's bar of common places is the one of 2013–2014, rebuilt from a January 2013 screenshot.

### The interface

- The 2014 control bar along the bottom (VIP, 表情, chat line, 动作, 地图, 人物, 精灵, 战术, 好友,
  小屋, 商城, 能量) and the place plate with the scene's name and the 周刊 and 指引 icons are rebuilt
  from a game screenshot of January 2014 that survives inside a 2014 file (the 2014 modules are
  lost; the live ones need FairyGUI). The chat line talks to the room; the buttons open their
  panels (the later designs where the 2014 ones are lost): the user card, the 精灵 bag, the
  friends, the mall, the energy panel, the 2014 周刊 of 29 September 2014 and the 2013 奥奇指引.
- The HUD of autumn 2014: the HUD activities' icons in the four top-left slots (their 2014 panels
  open, with their buttons), the activities' own icons in the three top-right slots by the 周刊
  book; the activities' things in the scenes open their panels.
- The 2014 精灵背包 is rebuilt: no copy and no screenshot of the whole bag survives, so it is put
  together after the parts the 2014 奥奇指引 book shows (the row of 精灵 balls, the 精灵's card
  with its buttons, the item grid, 全体恢复), with the book's own pictures of its buttons. The
  2014 奥奇商城 and 个人信息 are rebuilt in the same way. A new player wears the red 新手 set of
  2014.

### 精灵 and battles

- The wild 精灵 of the 2014 configuration stand in their scenes (风铃路口's 一叶兽 …); click one to
  fight it. The battle module is the live one rebuilt for the 2014 client, with the 2014 loading
  screen, backgrounds, battle figures and skill effects. The server fights by simple rules of this
  project (the 2014 server is lost).
- Battles bring experience, levels and evolution, and may catch the wild 精灵.
- 战术 opens (in the later panel: the 2014 one is lost) with the 2014 formations.
- 王者之路 runs on its 2014 pictures (from 乐天's 冒险大全 in 乐天庄园): its guards fight in turn.
- For testing, the page has a 工具箱 under the game, which gives any of the 2,261 精灵 of
  2012–2015 at a level (the first three of the bag fight), and a 沙盒, which sets up a fight
  against 精灵 of your choice. Neither is part of the 2014 game.

### Quests, home and activities

- A new player starts with the newbie quests of 2012, rebuilt after the 2012 walkthrough (the
  scripts of 2012–2014 are lost): 乐飞 in the 精灵中心 and the choice of the first 精灵 (小酷, 小爆,
  小蓝), 林林奇's 精灵球, catching a 小土猪, 格兰特's 战术, the 魔术之泉 and 乐乐's 小迈 (the page's
  跳过引导 ends a step).
- The 576 quests of 2012–2014 are listed in the quest panel and kept by the server; NPCs stand in
  the scenes with their talk and quest marks. The scene scripts of 2014 all start.
- 家园: the 小屋 with its furniture (家具摆设), the house bar of the four NPC houses (林林奇, 诗诗,
  乐乐, 咚咚) to visit, and the 农场: its sixteen fields (six open), its first-visit lesson, a
  present of seeds, planting, picking. The server keeps the player's things (金币 …), the 小屋 and
  the 农场.
- The activities of autumn 2014 put their things in the scenes and open their panels.
- The mini-games open from their machines in the scenes (精灵连连看 in 精灵中心 …), play, and pay
  金币 for the score.

### Not yet

- 动作 has nothing to do: no 2014 actions survive.
- Most activities open on their first state but do not give their rewards yet (满级龙凤签到送,
  1钻经验步步高 and 圣灵系列精灵's 卡之灵 do).
- Some scenes redrawn after 2014 (the town around 奥奇广场) still show their later pictures, for
  want of a clean 2014 picture.

## Quick start

Requirements: Node.js 22.18 or newer, Java 11 or newer, Python 3, `curl` and `unzip`, on Linux,
macOS or WSL.

```bash
python3 tools/fetch_game.py   # download the game files into game/ (百田's CDN and the Wayback Machine)
npm ci
pip install opencv-contrib-python-headless numpy pillow   # once (the 2013–2014 pictures are cut with OpenCV and Pillow)
npm run build:swf             # compile the rebuilt modules into build/rebuilt/
python3 tools/restore_scene_art.py            # put the 2014 backdrops back into redrawn scenes
npm run build                 # assemble the site in dist/
npm run serve                 # serve dist/ at http://127.0.0.1:8080/
```

The first `build:swf` downloads the compiler tools into `.toolchain/`. Open the page from
`http://127.0.0.1`, `http://localhost` or an `https://` address: the page needs a service worker,
which browsers allow only there.

To test:

```bash
npm test                      # the server's unit tests
npm run check                 # type-check the server
npm run e2e -- --login        # boot the built site in headless Chrome (work/e2e/: screenshots, console, requests)
node server/test/e2e/scenes2014.mjs --map     # visit every scene and open the world map (work/e2e-scenes/)
```

[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) has the other test runs and the tools.

## Getting the game files

`tools/fetch_game.py` reads `tools/data/game-sources.jsonl`, which gives the download URL of every
file and its SHA-1; a file is kept only if it matches. 百田 replaces files on its CDN from time to
time; files that no longer match are listed in `work/fetch-game-report.json`, and
`--keep-changed` keeps the newer copies instead. `--verify-only` only checks the files already in
`game/`.

百田's CDN is not steady, so the files can also be kept as tar files (`tools/pack_game.py`; unpack
them at the repository's root with `for t in aoqi-game-*.tar; do tar -xf "$t"; done`, then
`fetch_game.py` only checks them and fetches what is missing). Attached to a release tagged
`game-files` (or the tag in the repository variable `GAME_RELEASE`), the workflow unpacks them
before it downloads anything.

`tools/live_archive.py` made the archive (it asks the CDN for every candidate path, dates each by
its `Last-Modified` header and downloads those of 2012–2015); `tools/make_game_root.py` assembles
`game/` and the source list from it. [docs/ARCHIVE.md](docs/ARCHIVE.md) tells what survives and
where each part comes from.

## Deploying

`dist/` can be served by any static web host. For GitHub Pages, the workflow
`.github/workflows/pages.yml` unpacks the game files of the `game-files` release, downloads what is
still missing (unless `game/` is in the repository), runs the tests, builds the modules and the
site and pushes `dist/` to the `gh-pages` branch when it is run by hand (Actions → "Build and
publish" → Run workflow). Publish that branch under Settings → Pages → Build and deployment →
Source: Deploy from a branch, `gh-pages`, `/ (root)` (see "Publishing" in
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md)).

## Repository layout

| Path | What |
| --- | --- |
| `game/` | 百田's files at the URLs the 2014 client asks for, with `FILES.jsonl` (one line a file) |
| `rebuild/` | the rebuilt modules' ActionScript (`src/`), the generated classes (`gen/`), the reconstructed server files (`static/`) and the build scripts (`build/`) |
| `server/` | the server emulator (`src/core/`), the 2014 game server (`src/game/sfs2014/`), the in-page bundle and service worker (`src/browser/`), the tests (`test/`) |
| `web/` | the page |
| `scripts/` | the site build and a local server |
| `tools/` | the archive, generation and report tools, and their data (`tools/data/`) |
| `docs/` | the documentation below |

## Documentation

| Document | Contents |
| --- | --- |
| [docs/FEATURES.md](docs/FEATURES.md) | What works, each 2014 service's state, the scenes, the surviving content, the plan |
| [docs/ARCHIVE.md](docs/ARCHIVE.md) | What survives of the 2014 client, where each part comes from, what is lost |
| [docs/IMPLEMENTATION.md](docs/IMPLEMENTATION.md) | How it works: the boot, the rebuilt modules, the server, battles, scenes |
| [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md) | Building, testing, the folders and tools, remaking the archive, publishing |

## Licence

The code written for this project is GPL-3.0 (`LICENSE`). 百田's game files are not, and this
project grants no rights to them: see [NOTICE.md](NOTICE.md).
