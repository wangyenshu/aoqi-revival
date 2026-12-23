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
if [ -z "$ROYALE" ] || [ -z "$PLAYERGLOBAL" ] || [ -z "$FFDEC" ]; then
  [ -f "$ROOT/.toolchain/env.sh" ] || sh "$HERE/setup-toolchain.sh" "$ROOT/.toolchain"
  . "$ROOT/.toolchain/env.sh"
fi
export ROYALE PLAYERGLOBAL FFDEC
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
build() {
  src="$SRC/$1"; main="$(echo "$2" | tr . /).as"; mod="$3"; swf="$WORK/swf/$(echo "$mod" | tr / _).swf"
  if ! sh "$HERE/as3c.sh" "$src" "$main" "$swf" > "$WORK/$(echo "$mod" | tr / _).log" 2>&1 || [ ! -f "$swf" ]; then
    cat "$WORK/$(echo "$mod" | tr / _).log" >&2
    echo "FAILED $mod" >&2
    exit 1
  fi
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
sh "$HERE/build-core.sh" "$WORK/swf/library_interfaces.swf" > "$WORK/library_interfaces.log" 2>&1 || true
if [ ! -f "$WORK/swf/library_interfaces.swf" ] || grep -qE " (Error|Syntax error): " "$WORK/library_interfaces.log"; then
  grep -E " (Error|Syntax error): " "$WORK/library_interfaces.log" | head -20 >&2
  echo "FAILED library/interfaces" >&2
  exit 1
fi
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
# Later modules rebuilt from their decompiled live copies with patches (tools/gen_module.py,
# tools/data/module-patches.json): the world map and the battle module (their 2014 copies are
# lost). The battle module's decompiled code names later engines it does not use in 2014 (Spine):
# compiled without the strict type checks.
SRC="$ROOT/rebuild/gen"
build map           mmo.map.DocClass                map/map_service
export AS3C_FLAGS="-strict=false"
build battle        mmo.battle.DocClass             battle/battle
unset AS3C_FLAGS
SRC="$ROOT/rebuild/src"
# Files the rebuilt client reads that the 2014 servers gave (static/: start.xml …).
cp -R "$ROOT/rebuild/static/." "$OUT/"
n="$(find "$OUT" -type f | wc -l | tr -d ' ')"
echo "built $n files into $OUT"
