#!/bin/sh
# Compile library/interfaces.swf: the service container (rebuild/src/interfaces) and every class
# tools/gen_core.py took from the live libraries (rebuild/gen/core), which the 2014 modules name.
# All of them go into this one library, the second one the 2014 loader loads; the other libraries
# hold their own document classes. Needs rebuild/out/libswc/loader.swc (build-swf.sh makes it).
# Compiled for Flash Player 11.1 (playerglobal 11.1, SWF 14): the live FairyGUI it holds calls
# Flash Player 11 methods.
#   rebuild/build/build-core.sh [out.swf]
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="${1:-$ROOT/rebuild/out/swf/library_interfaces.swf}"
if [ -z "$ROYALE" ] || [ -z "$PLAYERGLOBAL11" ]; then . "$ROOT/.toolchain/env.sh"; fi
mkdir -p "$(dirname "$OUT")"
CFG="$HERE/empty-config.xml"
java -Xmx3g -Droyalelib="$ROYALE/frameworks" -jar "$ROYALE/lib/mxmlc.jar" -load-config="$CFG" \
  -external-library-path+="$PLAYERGLOBAL11" -external-library-path+="$ROOT/rebuild/out/libswc/loader.swc" \
  -source-path+="$ROOT/rebuild/src/interfaces" -source-path+="$ROOT/rebuild/gen/core" \
  -source-path+="$ROOT/rebuild/src/socketserver" -source-path+="$ROOT/rebuild/src/shared" -source-path+="$ROOT/rebuild/src/uiskin" \
  -target-player=11.1 -swf-version=14 -static-link-runtime-shared-libraries=true -debug=false -optimize=true \
  -show-actionscript-warnings=false -default-size 960 560 -default-frame-rate 25 \
  -output="$OUT" "$ROOT/rebuild/src/interfaces/mmo/interfaces/ServiceContainer.as" 2>&1 | grep -v "JAVA_TOOL_OPTIONS\|_JAVA_OPTIONS"
