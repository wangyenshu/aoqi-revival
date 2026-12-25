#!/bin/sh
# Build the rebuilt 2014 modules from rebuild/src into one folder, served above game/ by
# the static site (build/rebuilt/<host>/<path>, the URLs the 2014 client asks for).
#   rebuild/build/build-swf.sh [out-dir]        (default build/rebuilt)
# The tools come from .toolchain/ (rebuild/build/setup-toolchain.sh, run here when
# missing) unless ROYALE, PLAYERGLOBAL and FFDEC are set. Java 11+ and Node are needed.
#
# The 2014 libraries are lost, so they are rebuilt first, in the order the 2014 loader
# loads them (config/config.swf?140929 <libs>); each one is turned into an SWC (FFDec
# -swf2swc) that the modules after it compile against. The 2014 loader itself
# (loader.swf?20140930, from the Wayback Machine) is the first SWC.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="${1:-$ROOT/build/rebuilt}"
GAME="$ROOT/game"
SRC="$ROOT/rebuild/src"
WORK="$ROOT/rebuild/out"
if [ -z "$ROYALE" ] || [ -z "$PLAYERGLOBAL" ] || [ -z "$PLAYERGLOBAL11" ] || [ -z "$FFDEC" ]; then
  # (an older toolchain without playerglobal 11.1 is completed by setup-toolchain.sh)
  { [ -f "$ROOT/.toolchain/env.sh" ] && grep -q PLAYERGLOBAL11 "$ROOT/.toolchain/env.sh"; } || sh "$HERE/setup-toolchain.sh" "$ROOT/.toolchain"
  . "$ROOT/.toolchain/env.sh"
fi
export ROYALE PLAYERGLOBAL PLAYERGLOBAL11 FFDEC
LOADER="$GAME/aoqi.100bt.com/play/loader.swf%3F20140930"
[ -f "$LOADER" ] || { echo "missing $LOADER: the game files are not there (python3 tools/fetch_game.py)" >&2; exit 1; }

export LIBSWC="$WORK/libswc"
rm -rf "$WORK"
mkdir -p "$LIBSWC" "$WORK/swf"
java -jar "$FFDEC" -swf2swc "$LIBSWC/loader.swc" "$LOADER" > /dev/null 2>&1
[ -f "$LIBSWC/loader.swc" ] || { echo "could not make loader.swc" >&2; exit 1; }

# 2014 pictures the rebuilt modules show, taken from the 2014 files at build time (not kept in
# rebuild/src): the full-screen picture of the 2014 loader (image 134 of loader.swf?20140930,
# in its FullScreenLoadingSprite), the backdrop of the rebuilt start screen.
ART="$WORK/art"
mkdir -p "$ART"
java -jar "$FFDEC" -selectid 134 -format image:png -export image "$WORK/loaderimg" "$LOADER" > /dev/null 2>&1
cp "$WORK/loaderimg/134.png" "$ART/loaderbg.png" || { echo "could not take the 2014 loader's picture" >&2; exit 1; }
# … and the one picture of the 2014 game screen (image 98 of
# interactext/spshieldfrog/frogcollectchipgame_res.swf, uploaded 2014-01-09), whose control bar,
# place plate and icons the rebuilt control bar is drawn with (with the mask of
# tools/gen_hud_mask.py, rebuild/src/controlbar/art).
HUDSHOT="$GAME/aoqi.100bt.com/play/interactext/spshieldfrog/frogcollectchipgame_res.swf"
java -jar "$FFDEC" -selectid 98 -format image:png -export image "$WORK/hudimg" "$HUDSHOT" > /dev/null 2>&1
cp "$WORK/hudimg/98.png" "$ART/hud2014.png" || { echo "could not take the 2014 picture of the game screen" >&2; exit 1; }
# … and the parts of the 2014 精灵背包 the 2014 奥奇指引 book shows (images 309 and 93 of
# catalog/aoqiguide/aoqiguide2.swf, uploaded 2014-01-09): its buttons, cut by tools/cut_bag2014.py
# for the rebuilt bag (rebuild/src/petpackage2014).
GUIDE="$GAME/aoqi.100bt.com/play/catalog/aoqiguide/aoqiguide2.swf"
java -jar "$FFDEC" -selectid 309,93 -format image:png -export image "$WORK/bagimg" "$GUIDE" > /dev/null 2>&1
python3 "$ROOT/tools/cut_bag2014.py" --img "$WORK/bagimg" --out "$ART" > /dev/null || { echo "could not cut the 2014 bag's buttons" >&2; exit 1; }
# … and a screenshot of the world map of January 2013 (a Wayback capture of the official site, in
# game/), whose bar of common places the rebuilt map shows (mmo.revival.MapPlaces2014); cut out by
# tools/make_map_bar2013.py (Python with OpenCV: pip install opencv-contrib-python-headless).
MAPSHOT="$GAME/aoqi.100bt.com/xinde/1358233228967_.jpg"
[ -f "$MAPSHOT" ] || { echo "missing $MAPSHOT (python3 tools/fetch_game.py)" >&2; exit 1; }
python3 "$ROOT/tools/make_map_bar2013.py" --shot "$MAPSHOT" --out "$ART" > /dev/null || { echo "could not cut the 2013 bar of the world map (OpenCV?)" >&2; exit 1; }
export GEN="$ART"
export SHARED="$SRC/shared"

PLAY="$OUT/aoqi.100bt.com/play"
rm -rf "$OUT/aoqi.100bt.com"
mkdir -p "$PLAY"
# <source dir> <document class> <module path> [lib: later modules compile against it]
# The compiler (Apache Royale 0.9.12) now and then fails on a type it resolves in parallel threads
# ("Implicit coercion of a value with static type __AS3__.vec.Vector$object …" in a file that
# compiles on the next run): a failed compile is tried again, up to three times in all.
build() {
  src="$SRC/$1"; main="$(echo "$2" | tr . /).as"; mod="$3"; swf="$WORK/swf/$(echo "$mod" | tr / _).swf"
  log="$WORK/$(echo "$mod" | tr / _).log"
  for try in 1 2 3; do
    rm -f "$swf"
    if sh "$HERE/as3c.sh" "$src" "$main" "$swf" > "$log" 2>&1 && [ -f "$swf" ]; then break; fi
    if [ "$try" = 3 ]; then
      cat "$log" >&2
      echo "FAILED $mod" >&2
      exit 1
    fi
    echo "compiling $mod again (try $((try + 1)))" >&2
  done
  mkdir -p "$(dirname "$PLAY/$mod")"
  cp "$swf" "$PLAY/$mod.swf"
  if [ "$4" = lib ]; then
    java -jar "$FFDEC" -swf2swc "$LIBSWC/$(echo "$mod" | tr / _).swc" "$swf" > /dev/null 2>&1
  fi
  echo "built $mod.swf"
}
build util          mmo.common.Util                 library/util lib
# library/interfaces: the service container and the classes of the lost libraries taken from the
# live ones (rebuild/gen/core, tools/gen_core.py), all in one SWF (build-core.sh).
for try in 1 2 3; do
  rm -f "$WORK/swf/library_interfaces.swf"
  sh "$HERE/build-core.sh" "$WORK/swf/library_interfaces.swf" > "$WORK/library_interfaces.log" 2>&1 || true
  if [ -f "$WORK/swf/library_interfaces.swf" ] && ! grep -qE " (Error|Syntax error): " "$WORK/library_interfaces.log"; then break; fi
  grep -E " (Error|Syntax error): " "$WORK/library_interfaces.log" | head -20 >&2
  if [ "$try" = 3 ]; then
    echo "FAILED library/interfaces" >&2
    exit 1
  fi
  echo "compiling library/interfaces again (try $((try + 1)))" >&2
done
mkdir -p "$PLAY/library"
cp "$WORK/swf/library_interfaces.swf" "$PLAY/library/interfaces.swf"
java -jar "$FFDEC" -swf2swc "$LIBSWC/library_interfaces.swc" "$WORK/swf/library_interfaces.swf" > /dev/null 2>&1
echo "built library/interfaces.swf"
build common        mmo.common.DocClass             library/common lib
build socketserver  mmo.ServerClient                library/socketserver lib
build socketclient  mmo.framework.comm.ClientDocClass library/socketclient lib
# library/uiskin and library/materialdata: their live copies need nothing of the live loader (the
# skins of the UI and the material tables): served from game/ as later copies (tools/data/later.jsonl).
build avatarservice mmo.avatar.DocClass             material/avatarservice lib
build materialservice mmo.material.DocClass         material/materialservice lib
build login         mmo.login.login.DocClass        login/loginservice
build play          mmo.play.DocPlay                play
# The 2014 control bar, place plate and side icons, drawn from the 2014 picture of them.
build controlbar    mmo.controlbar.DocClass         controlbar/controlbar
build commonhud     mmo.commonhudv2.DocClass        commonhud/commonhud
# The picture of the 2014 loading screen (loader_res.swf: the 2014 copy is lost), the official site's
# promotion of the week of the 2014 client.
build loaderres     mmo.loader.loadingsprite.DocClass loader_res
# The 2014 精灵背包, put together after the parts of it the 2014 奥奇指引 book shows (its buttons are
# the book's pictures, cut above).
build petpackage2014 mmo.petpackage2014.DocClass    petpackage/petpackage2014
# The 2014 奥奇商城 around its surviving 2014 pieces (the rolling ad, the item panels), and the 2014
# 个人信息 card (no picture of it survives: drawn in the look of the 2014 bag).
build mall2014      mmo.mall2014.DocClass           rmbshoppingmall/rmbshoppingmall2014
build usercard2014  mmo.usercard2014.DocClass       usercard/usercard2014
# The 2014 王者之路 on its surviving 2014 pictures (kingroad/kingroadservice_res.swf).
build kingroad2014  mmo.kingroad2014.DocClass       kingroad/kingroadservice2014
# The newbie quests of 2012 (their 2012–2014 scripts are lost; the CDN keeps the rewrite of 2016):
# rebuilt after the 2012 walkthrough, with the quest's surviving tip panels (tasktips0, tasktips1).
build task0of2012   mmo.task0.DocClass              taskext/task0
build task1of2012   mmo.task1.DocClass              taskext/task1
# 阵型学习 of 战术空间, 大地空间 and 天空空间 in its 2014 flow (the CDN keeps the rewrite of 2016,
# which only hands out the 九宫精灵's eggs): served in place of the later copy.
build formationstudy2014 mmo.interact.ext.formationstudy.DocClass interactext/formationstudy
# The HUD icon places of 2014 (the slots of the January 2014 game screenshot).
build iconservice2014 mmo.iconservice2014.DocClass  baseservice/iconservice
# The 精灵图鉴 (the 2012–2014 petcollection is lost; the later ones are FairyGUI panels).
build petcollection2014 mmo.petcollection2014.DocClass petcollection/petcollection2014
build viphandbook2014 mmo.viphandbook2014.DocClass viphandbook/viphandbook2014
build petwarehouse2014 mmo.petwarehouse2014.DocClass petwarehousev2/petwarehouse2014
build jewel2014     mmo.jewel2014.DocClass          jewel/service/jewelservice2014
build taskpanel2014 mmo.taskpanel2014.DocClass      taskpanel/taskpanel2014
build roboticon2014 mmo.roboticon2014.DocClass      robot/roboticonservice2014
build kingroadguarder2014 mmo.interact.ext.kingroad.DocClass interactext/kingroadguarder
# Later modules rebuilt from their decompiled live copies with patches (tools/gen_module.py,
# tools/data/module-patches.json): the world map, the 周刊, 奥奇指引, the house furniture service
# (with the house base classes of house/housecommon, which its houses extend) and the battle module
# (their 2014 copies are lost). The battle module's decompiled code names later engines it does not use in 2014 (Spine):
# compiled without the strict type checks.
SRC="$ROOT/rebuild/gen"
build map           mmo.map.DocClass                map/map_service
build weekly        mmo.weekly.DocClass             weekly/weekly
build npc           mmo.npcservice.DocClass         npc/npcservice
build interact      mmo.interact.service.DocClass   interact/interactservice
# The later interact helper (interact/interacthelper, 2026): its skill-icon preload gives the 2014
# loader a callback (tools/data/module-patches.json).
build interacthelper mmo.interacthelper.InteractHelper interact/interacthelper
# The quest list of 2012–2014 (tools/gen_taskdefines2014.py: the live list cut to the quests of those
# years, with the newbie quests of before 2016).
build taskdefines   mmo.taskdefines.DocClass        task/taskdefines
export AS3C_FLAGS="-strict=false"  # its drop list names skins of its own resource file (Tp_…)
build aoqiguide     mmo.aoqiguide.DocClass          aoqiguide/aoqiguideservice
unset AS3C_FLAGS
build housefurniture mmo.housefurniture.DocClass    house/housefurnitureservice
export AS3C_FLAGS="-strict=false"  # its libraries' decompiled code (as3xls, the Flex resource classes)
build newactivity   mmo.newactivity.NewActivityDoc  newactivity/newactivityservice
unset AS3C_FLAGS
export AS3C_FLAGS="-strict=false"
build battle        mmo.battle.DocClass             battle/battle
unset AS3C_FLAGS
SRC="$ROOT/rebuild/src"
# Files the rebuilt client reads that the 2014 servers gave (static/: start.xml …).
cp -R "$ROOT/rebuild/static/." "$OUT/"
n="$(find "$OUT" -type f | wc -l | tr -d ' ')"
echo "built $n files into $OUT"
