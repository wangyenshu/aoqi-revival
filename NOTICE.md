# Copyright, licences and acknowledgements

## 奥奇传说 belongs to 百田

奥奇传说 is a web game developed by 广州百田信息科技有限公司 (百田, 100bt.com),
first released in 2012. The game's files, artwork, music, text, data and
program code are 百田's. This project is not affiliated with 百田 and is not
endorsed by it.

The repository contains 百田's material for preservation and study. The GPL
licence below does not apply to it, and this project grants no rights to it.

## Copyright and licence of this project

Copyright (C) the aoqi-revival contributors.

The work written for this project is free software: you can redistribute it
and/or modify it under the terms of the GNU General Public License, version 3
(SPDX: `GPL-3.0-only`). It is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. The full text is in
[`LICENSE`](LICENSE).

This covers, unless an exception below applies: `server/`, `web/`, `scripts/`,
`tools/`, `rebuild/build/`, `.github/`, `docs/`, `README.md`, this file, and the
ActionScript in `rebuild/src/` written for this project (files whose header
says REBUILT, REVIVAL or RECONSTRUCTED and that do not say their code was
taken from a 百田 module).

`server/src/core/`, `server/src/browser/`, `scripts/`, parts of `tools/` and
`rebuild/build/` come from aola-revival (GPL-3.0, the same author).

## Exceptions

### 百田's material (not GPL)

- `game/`: every game file (SWF, pictures, music, configuration, the 2014
  manifest).
- `rebuild/static/`: `start.xml`, 百田's file reconstructed.
- `tools/data/`: the lists of 百田's files and their sources.
- In `rebuild/src/`: code decompiled from 百田's SWFs, used unchanged or
  adapted: the service container and builder in `interfaces/` and the whole
  of `socketserver/` (from the 2013 奥拉星 libraries of 百田's framework). The
  changes this project made to such files are offered under the GPL to the
  extent the contributors hold rights in them; the rest remains 百田's.
- `rebuild/gen/core/`: classes decompiled from the live libraries (2026) by
  `tools/gen_core.py`, as they are or as stubs; and the service table
  `rebuild/src/interfaces/mmo/interfaces/ServiceConfig.as`, written from the
  live one by `tools/gen_service_config.py`.
- Scene files of `game/` whose backdrop `tools/restore_scene_art.py` replaced
  (origin `restored` in `game/FILES.jsonl`; the list is
  `tools/data/scene-art-2014.json`): the backdrop is cut from a 2014 picture
  of 百田's (the 奥奇广场 of January 2014 from a game screenshot inside
  `play/interactext/spshieldfrog/frogcollectchipgame_res.swf`), the rest is
  the later file.
- The 2014 control bar's pictures (`rebuild/src/controlbar/`): cut at build
  time from that same January 2014 screenshot; this project wrote only the
  code and the mask of the parts (`tools/gen_hud_mask.py`).
- The world map's 2013 bar of common places (`mmo.revival.MapPlaces2014`): cut at
  build time from a screenshot of 百田's official site of January 2013 (a capture in
  `game/`); this project wrote the code, the shape of the cut
  (`rebuild/src/shared/art/map2013-bar-mask.png`, `tools/make_map_bar2013.py`)
  and the walk areas of the restored 奥奇广场 (`mmo.revival.WalkAreas2014`).
- The tar files `tools/pack_game.py` makes: they hold `game/`.
- `rebuild/gen/map/` and `rebuild/gen/battle/`: the world map and the battle module
  decompiled from the live `map/map_service.swf` and `battle/battle.swf` by
  `tools/gen_module.py`, with this project's patches (`tools/data/module-patches.json`).
- `server/src/game/sfs2014/data/`: the 精灵 of 2014 and the scenes' wild 精灵, taken from
  百田's pet dictionary (`pet/petdictionarydata.swf`) and 2014 configuration by
  `tools/gen_pets2014.py` and `tools/gen_wild2014.py`. The battle rules of
  `server/src/game/sfs2014/battle.ts` are this project's (the 2014 server is lost).
- The stand-ins of later services (`rebuild/src/interfaces/mmo/revival/standin/`, written
  by `tools/gen_standins.py`) implement 百田's live interfaces; their code is this project's.
- Everything in `build/` and `dist/` that comes from `game/`, and
  `dist/scenes.json` (the scene names of the 2014 configuration).

The built site (`dist/`) contains 百田's files. Publish it only where you are
allowed to.

### Third-party code

Installed by `npm ci` (not in the repository):

| Package | Used for | Licence |
| --- | --- | --- |
| `@ruffle-rs/ruffle` 0.7.1 | the Flash Player emulator; copied into `dist/ruffle/` | MIT or Apache-2.0 |
| `ws` | WebSocket bridge of a Node server | MIT |
| `esbuild` | bundles the emulator and the service worker | MIT |
| `typescript` | type checking | Apache-2.0 |
| `playwright` | automated browser tests | Apache-2.0 |
| `@types/node`, `@types/ws` | type definitions | MIT |

Downloaded by `rebuild/build/setup-toolchain.sh` into `.toolchain/` (not in the
repository; checksums pinned):

| Tool | Used for | Licence |
| --- | --- | --- |
| Apache Royale 0.9.12 (`@apache-royale/royale-js-swf`) | the ActionScript 3 compiler (mxmlc) | Apache-2.0 |
| `playerglobal.swc` 10.1, from github.com/nexussays/playerglobal | the Flash Player 10.1 API to compile against | Adobe's terms for the Flex SDK files |
| JPEXS Free Flash Decompiler 26.4.0 | turns the 2014 loader and the rebuilt libraries into SWCs | GPL-3.0 (application), LGPL-3.0 (library) |

## Acknowledgements

- **百田 (广州百田信息科技有限公司)** made 奥奇传说 and still keeps thousands of
  its 2012–2014 files on the game's CDN, with their upload dates.
- **The Internet Archive's Wayback Machine** kept the 2014 boot chain: the
  entry SWF, the loader, the manifest and the configuration.
- **aola-revival** gave the architecture and the emulator core.
- **Ruffle**, **JPEXS Free Flash Decompiler**, **Apache Royale** and
  **nexussays/playerglobal**.
